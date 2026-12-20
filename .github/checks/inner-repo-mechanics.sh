#!/usr/bin/env bash
# Fixture-based inspection of the Agent Docs inner repo mechanics.
# Run with: bash .github/checks/inner-repo-mechanics.sh
# No test runner or project config is needed; all state lives in a temp repo.
set -eu

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$script_dir/fixture-setup.sh"

# Creation: standalone inner repo with its own .git and an inner main commit.
[ -d "$agent_docs/.git" ] && [ ! -f "$agent_docs/.git" ] || fail "inner repo has no standalone .git directory"
[ "$(git -C "$agent_docs" symbolic-ref --short HEAD)" = main ] || fail "inner HEAD is not main"
[ -n "$inner_init_commit" ] || fail "inner main has no commit"
ok "standalone inner repo at the main gitdir path with inner main"

# Seed main with the durable record: glossary, adr, design, and research.
mkdir -p "$agent_docs/adr" "$agent_docs/design/combat" "$agent_docs/design/economy" "$agent_docs/research"
printf '# Domain\n\n' > "$agent_docs/glossary.md"
printf '# 0001 Seed decision\n\nA seed ADR.\n' > "$agent_docs/adr/0001-seed.md"
printf '# Damage\n\nLast modified: 2026-01-01\n\nWeapons deal damage in whole points.\nArmour subtracts one point.\n' > "$agent_docs/design/combat/damage.md"
printf '# Currency\n\nLast modified: 2026-01-01\n\nCoin is the only currency.\n' > "$agent_docs/design/economy/currency.md"
printf '# Trade\n\nLast modified: 2026-01-01\n\nGoods trade at listed prices.\n' > "$agent_docs/design/economy/trade.md"
printf 'Finding from a primary source.\n' > "$agent_docs/research/2026-01-01-topic.md"
git -C "$agent_docs" add adr design glossary.md research
git -C "$agent_docs" commit -qm "Seed durable record"
durable_damage="$(git -C "$agent_docs" show main:design/combat/damage.md)"
durable_design="$(git -C "$agent_docs" ls-tree -r main design)"
ok "durable record seeded on inner main"

# Work items: directories under dev/, one per plain effort slug.
slug=alpha-feature
case "$slug" in */*) fail "slug is not plain";; esac
mkdir -p "$agent_docs/dev/$slug/tickets" "$agent_docs/dev/$slug/adr" "$agent_docs/dev/$slug/design/combat" "$agent_docs/dev/$slug/design/magic"
printf 'Status: ready-for-agent\n\n# Shiny feature\n' > "$agent_docs/dev/$slug/spec.md"
printf 'Blocked by: none\n\n# 01 slice\n' > "$agent_docs/dev/$slug/tickets/01-slice.md"
printf '# 0002 Effort decision\n\nAn effort ADR.\n' > "$agent_docs/dev/$slug/adr/0002-effort.md"
printf 'cancellation: ending an order before fulfilment\n' > "$agent_docs/dev/$slug/glossary.md"
cp "$agent_docs/design/combat/damage.md" "$agent_docs/dev/$slug/design/combat/damage.md"
sed -i 's/^Last modified: 2026-01-01$/Last modified: 2026-02-01/; /^Armour /d; s/^Weapons deal damage in whole points\.$/Weapons deal damage in whole points, doubled on a critical hit./' "$agent_docs/dev/$slug/design/combat/damage.md"
printf '# Spell cost\n\nLast modified: 2026-02-01\n\nSpells spend mana.\n' > "$agent_docs/dev/$slug/design/magic/spell-cost.md"
printf '# Retired design subjects\n\n- economy/currency.md\n' > "$agent_docs/dev/$slug/design/retired.md"
git -C "$agent_docs" add "dev/$slug"
git -C "$agent_docs" commit -qm "Work-item docs"
for f in "dev/$slug/spec.md" "dev/$slug/tickets/01-slice.md" "dev/$slug/adr/0002-effort.md" "dev/$slug/glossary.md" "dev/$slug/design/combat/damage.md" "dev/$slug/design/magic/spell-cost.md" "dev/$slug/design/retired.md"; do
  git -C "$agent_docs" cat-file -e "main:$f" || fail "$f missing from inner main"
done
if git -C "$agent_docs" show main:glossary.md | grep -q cancellation; then fail "provisional glossary term leaked into the durable record"; fi
if git -C "$agent_docs" ls-tree -r --name-only main adr | grep -q 0002; then fail "provisional ADR leaked into the durable record"; fi
if git -C "$agent_docs" show main:design/combat/damage.md | grep -q critical; then fail "design draft change leaked into the durable record"; fi
if git -C "$agent_docs" ls-tree -r --name-only main design | grep -q '^design/magic/'; then fail "new design subject leaked into the durable record"; fi
if git -C "$agent_docs" ls-tree -r --name-only main design | grep -q '^design/retired.md$'; then fail "effort retired list leaked into the durable record"; fi
[ "$(git -C "$agent_docs" show main:design/combat/damage.md)" = "$durable_damage" ] || fail "durable design subject changed before accept"
[ "$(git -C "$agent_docs" ls-tree -r main design)" = "$durable_design" ] || fail "durable design tree changed before accept"
[ "$(git -C "$agent_docs" symbolic-ref --short HEAD)" = main ] || fail "checkout left main"
ok "work-item writes, design drafts, and retired lists land in the effort directory on the single main branch"
ok "design drafts stay out of the durable record until accept"

# Targeted staging: another effort's uncommitted files stay out of the index.
mkdir -p "$agent_docs/dev/beta-feature"
printf 'Status: ready-for-agent\n\n# Beta\n' > "$agent_docs/dev/beta-feature/spec.md"
if git -C "$agent_docs" diff --cached --name-only | grep -q beta-feature; then fail "another effort's files were staged"; fi
assert_outer_untouched
ok "targeted staging leaves other efforts' files unstaged and the outer repo untouched"

# Accept promotes the effort's durable knowledge, then discards the directory.
cp "$agent_docs/dev/$slug/adr/"*.md "$agent_docs/adr/"
printf 'cancellation: ending an order before fulfilment\n' >> "$agent_docs/glossary.md"
for draft in "$agent_docs/dev/$slug/design"/*/*.md; do
  rel=${draft#"$agent_docs/dev/$slug/design/"}
  mkdir -p "$agent_docs/design/$(dirname "$rel")"
  cp "$draft" "$agent_docs/design/$rel"
done
while IFS= read -r subject; do
  git -C "$agent_docs" rm -q "design/$subject"
done < <(sed -n 's/^- //p' "$agent_docs/dev/$slug/design/retired.md")
prior_promote="$(git -C "$agent_docs" rev-parse main)"
git -C "$agent_docs" add adr design glossary.md
git -C "$agent_docs" diff --cached --quiet || git -C "$agent_docs" commit -qm "Promote durable knowledge from $slug"
git -C "$agent_docs" rm -r -q "dev/$slug"
git -C "$agent_docs" commit -qm "Close $slug"
git -C "$agent_docs" show main:adr/0002-effort.md | grep -q "Effort decision" || fail "accept did not promote the effort ADR"
git -C "$agent_docs" show main:glossary.md | grep -q cancellation || fail "accept did not promote the glossary term"
git -C "$agent_docs" show main:design/combat/damage.md | grep -q critical || fail "accept did not replace the durable design subject wholesale"
if git -C "$agent_docs" show main:design/combat/damage.md | grep -q Armour; then fail "accept left the prior durable design content behind"; fi
git -C "$agent_docs" show main:design/magic/spell-cost.md | grep -q mana || fail "accept did not promote the new design subject"
git -C "$agent_docs" show main:design/economy/trade.md | grep -q "listed prices" || fail "accept disturbed an unrelated durable design subject"
if git -C "$agent_docs" ls-tree -r --name-only main design | grep -q '^design/economy/currency.md$'; then fail "retired design subject still in main's tree"; fi
git -C "$agent_docs" show "$prior_promote:design/economy/currency.md" | grep -q "only currency" || fail "retired design subject's prior version is missing from history"
[ ! -e "$agent_docs/dev/$slug" ] || fail "accepted effort directory still exists on disk"
if git -C "$agent_docs" ls-tree -r --name-only main | grep -q "^dev/$slug/"; then fail "accepted effort directory still in main's tree"; fi
git -C "$agent_docs" show "main:research/2026-01-01-topic.md" | grep -q "primary source" || fail "accept disturbed the durable research record"
ok "accept promotes durable knowledge and design subjects wholesale, retires listed subjects into history, and discards the directory"

# Abandon discards the directory whole; the citation grep catches dangling references.
slug2=discarded-feature
mkdir -p "$agent_docs/dev/$slug2/design/combat"
printf 'abandoned-term: a term we later dropped\n' > "$agent_docs/dev/$slug2/glossary.md"
printf '# Damage\n\nLast modified: 2026-03-01\n\nWeapons deal damage in whole points, split across targets.\n' > "$agent_docs/dev/$slug2/design/combat/damage.md"
printf '# Retired design subjects\n\n- economy/trade.md\n' > "$agent_docs/dev/$slug2/design/retired.md"
git -C "$agent_docs" add "dev/$slug2"
git -C "$agent_docs" commit -qm "Abandoned work"
design_before_abandon="$(git -C "$agent_docs" ls-tree -r main design)"
printf 'Cites dev/discarded-feature/glossary.md.\n' > "$agent_docs/dev/beta-feature/note.md"
if ! grep -rq "dev/$slug2" "$agent_docs/dev/beta-feature"; then fail "citation grep failed to find a dangling reference"; fi
git -C "$agent_docs" rm -r -q "dev/$slug2"
git -C "$agent_docs" commit -qm "Abandon $slug2"
[ ! -e "$agent_docs/dev/$slug2" ] || fail "abandoned effort directory still exists on disk"
if git -C "$agent_docs" show main:glossary.md | grep -q abandoned-term; then fail "abandoned glossary term reached the durable record"; fi
if git -C "$agent_docs" show main:design/combat/damage.md | grep -q "split across targets"; then fail "abandoned design draft reached the durable record"; fi
[ "$(git -C "$agent_docs" ls-tree -r main design)" = "$design_before_abandon" ] || fail "abandon left durable design changed"
git -C "$agent_docs" show "main:research/2026-01-01-topic.md" | grep -q "primary source" || fail "abandon disturbed the durable research record"
ok "abandon discards the directory and its design drafts, leaving durable design unchanged"

# Degradation outside a repo: no files written.
outside="$fixture/outside"
mkdir -p "$outside"
if git -C "$outside" rev-parse --git-common-dir >/dev/null 2>&1; then fail "fixture directory unexpectedly is a repo"; fi
[ -z "$(ls -A "$outside")" ] || fail "files were written outside a repo"
ok "outside a repo nothing is written"

# Git present, no repo: init first, then the inner repo can exist.
nonrepo="$fixture/nonrepo"
mkdir -p "$nonrepo"
git -C "$nonrepo" init -q -b main
nonrepo_common="$(git -C "$nonrepo" rev-parse --path-format=absolute --git-common-dir)"
git init -q -b main "$nonrepo_common/agent-docs"
[ -d "$nonrepo_common/agent-docs/.git" ] || fail "git init did not enable inner repo creation"
ok "a Git-present non-repo is initialized before Agent Docs"

# No transfer or promotion ran without a request.
[ -z "$(git -C "$agent_docs" remote -v)" ] || fail "fixture configured a remote without a request"
[ ! -e "$outer/docs" ] || fail "docs appeared in the outer repo's tree"
[ -z "$(git -C "$outer" ls-files docs)" ] || fail "docs files are tracked in the outer repo"
ok "no transfer or promotion ran without an explicit request"
