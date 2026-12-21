#!/usr/bin/env bash
# Fixture-based inspection of the Agent Docs mechanics.
# Run with: bash .github/checks/inner-repo-mechanics.sh
# No test runner or project config is needed; all state lives in a temp repo.
set -eu

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$script_dir/fixture-setup.sh"

# The creation flow's four steps, each written once: seed the docs refspace
# (the refs/agent-docs/ namespace) with an empty root commit, add the docs
# worktree detached on the ref, re-point its HEAD as a symref, and write the
# exclude entry. seed_docs_ref leaves the seed commit in $seed_commit.
seed_docs_ref() {
  seed_tree="$(git -C "$1" mktree </dev/null)"
  seed_commit="$(git -C "$1" commit-tree "$seed_tree" -m "Initialize Agent Docs")"
  git -C "$1" update-ref "$docs_ref" "$seed_commit"
}

add_docs_worktree() {
  git -C "$1" worktree add -q --detach .agent-docs "$docs_ref" >/dev/null
}

point_docs_head() {
  git -C "$1" symbolic-ref HEAD "$docs_ref"
}

exclude_docs_dir() {
  printf '.agent-docs/\n' >> "$(git -C "$1" rev-parse --path-format=absolute --git-common-dir)/info/exclude"
}

# The creation flow without the seed, used whenever an absent checkout is
# re-added: prune the stale registration, then add and re-point as in creation.
readd_docs_worktree() {
  git -C "$outer" worktree prune
  add_docs_worktree "$outer"
  point_docs_head "$agent_docs"
}

# Delete the checkout and re-add it; $1 names the scenario for the failures.
delete_checkout_and_readd() {
  rm -rf "$agent_docs"
  [ ! -e "$agent_docs" ] || fail "the checkout deletion did not remove the docs directory"
  readd_docs_worktree
  [ "$(git -C "$outer" rev-parse "$docs_ref")" = "$ref_before_repair" ] || fail "the $1 re-seeded the ref"
  [ "$(git -C "$agent_docs" symbolic-ref HEAD)" = "$docs_ref" ] || fail "the $1 did not restore the symref HEAD"
}

# Creation: seed the single ref with an empty root commit, add the worktree
# detached, re-point its HEAD at the ref, and exclude the directory.
seed_docs_ref "$outer"
add_docs_worktree "$outer"
if git -C "$agent_docs" symbolic-ref -q HEAD >/dev/null; then fail "the detached add left HEAD attached"; fi
[ "$(git -C "$agent_docs" rev-parse HEAD)" = "$seed_commit" ] || fail "the detached add did not land on the seed commit"
point_docs_head "$agent_docs"
exclude_docs_dir "$outer"

[ -f "$agent_docs/.git" ] || fail "the docs worktree has no .git link file"
[ "$(git -C "$agent_docs" symbolic-ref HEAD)" = "$docs_ref" ] || fail "the docs HEAD is not a symref to the single ref"
if git -C "$outer" cat-file -p "$docs_ref" | grep -q '^parent'; then fail "the seeded ref does not carry a root commit"; fi
[ -z "$(git -C "$outer" ls-tree -r "$docs_ref")" ] || fail "the seeded root commit is not empty"
grep -qx '.agent-docs/' "$(git -C "$outer" rev-parse --path-format=absolute --git-common-dir)/info/exclude" || fail "the exclude entry was not written"
git -C "$outer" worktree list | grep -q 'agent-docs' || fail "the docs worktree is not registered"
assert_outer_untouched
ok "creation seeds the ref with an empty root commit, adds the worktree detached, re-points HEAD, and writes the exclude entry"

# Refspace invisibility: the single ref (the refs/agent-docs/ namespace) is not a branch and stays off the branch list.
[ "$(git -C "$outer" for-each-ref --format='%(refname)' refs/agent-docs/)" = "$docs_ref" ] || fail "the refspace does not hold exactly the single ref"
if git -C "$outer" for-each-ref --format='%(refname)' refs/heads/ | grep -qv '^refs/heads/main$'; then fail "the outer branch list grew beyond main"; fi
ok "the docs refspace is invisible to the outer branch list"

# Resolution: repo root, subdirectory, and linked worktree resolve the one checkout.
git -C "$outer" worktree add -q --detach "$fixture/linked" >/dev/null
mkdir -p "$outer/sub/dir"
resolved_main=""
for loc in "$outer" "$outer/sub/dir" "$fixture/linked"; do
  resolved="$(git -C "$loc" worktree list --porcelain | sed -n 's/^worktree //p' | head -n1)/.agent-docs"
  if [ -z "$resolved_main" ]; then resolved_main=$resolved; fi
  [ "$resolved" = "$resolved_main" ] || fail "resolution from $loc diverged from the other locations"
  [ "$(git -C "$resolved" symbolic-ref HEAD)" = "$docs_ref" ] || fail "resolution from $loc did not reach the docs worktree"
  [ "$(git -C "$resolved" rev-parse HEAD)" = "$(git -C "$agent_docs" rev-parse HEAD)" ] || fail "the checkout resolved from $loc is not the docs worktree"
done
rm -rf "$outer/sub"
ok "every location resolves the docs worktree through the main worktree"

# Durable record: seeded on the single ref through the docs worktree.
mkdir -p "$agent_docs/adr" "$agent_docs/design/combat" "$agent_docs/design/economy" "$agent_docs/research"
printf '# Domain\n\n' > "$agent_docs/glossary.md"
printf '# 0001 Seed decision\n\nA seed ADR.\n' > "$agent_docs/adr/0001-seed.md"
printf '# Damage\n\nLast modified: 2026-01-01\n\nWeapons deal damage in whole points.\nArmour subtracts one point.\n' > "$agent_docs/design/combat/damage.md"
printf '# Currency\n\nLast modified: 2026-01-01\n\nCoin is the only currency.\n' > "$agent_docs/design/economy/currency.md"
printf '# Trade\n\nLast modified: 2026-01-01\n\nGoods trade at listed prices.\n' > "$agent_docs/design/economy/trade.md"
printf 'Finding from a primary source.\n' > "$agent_docs/research/2026-01-01-topic.md"
git -C "$agent_docs" add adr design glossary.md research
git -C "$agent_docs" commit -qm "Seed durable record"
durable_damage="$(git -C "$outer" show "$docs_ref:design/combat/damage.md")"
durable_design="$(git -C "$outer" ls-tree -r "$docs_ref" design)"
[ "$(git -C "$agent_docs" rev-parse HEAD)" = "$(git -C "$outer" rev-parse "$docs_ref")" ] || fail "docs commits do not move the single ref"
ok "durable record seeded on the single ref"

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
  git -C "$outer" cat-file -e "$docs_ref:$f" || fail "$f missing from the single ref"
done
if git -C "$outer" show "$docs_ref:glossary.md" | grep -q cancellation; then fail "provisional glossary term leaked into the durable record"; fi
if git -C "$outer" ls-tree -r --name-only "$docs_ref" adr | grep -q 0002; then fail "provisional ADR leaked into the durable record"; fi
if git -C "$outer" show "$docs_ref:design/combat/damage.md" | grep -q critical; then fail "design draft change leaked into the durable record"; fi
if git -C "$outer" ls-tree -r --name-only "$docs_ref" design | grep -q '^design/magic/'; then fail "new design subject leaked into the durable record"; fi
if git -C "$outer" ls-tree -r --name-only "$docs_ref" design | grep -q '^design/retired.md$'; then fail "effort retired list leaked into the durable record"; fi
[ "$(git -C "$outer" show "$docs_ref:design/combat/damage.md")" = "$durable_damage" ] || fail "durable design subject changed before accept"
[ "$(git -C "$outer" ls-tree -r "$docs_ref" design)" = "$durable_design" ] || fail "durable design tree changed before accept"
[ "$(git -C "$agent_docs" symbolic-ref HEAD)" = "$docs_ref" ] || fail "the docs worktree left the single ref"
ok "work-item writes, design drafts, and retired lists land in the effort directory on the single ref"
ok "design drafts stay out of the durable record until accept"

# Targeted staging: another effort's uncommitted files stay out of the index.
mkdir -p "$agent_docs/dev/beta-feature"
printf 'Status: ready-for-agent\n\n# Beta\n' > "$agent_docs/dev/beta-feature/spec.md"
if git -C "$agent_docs" diff --cached --name-only | grep -q beta-feature; then fail "another effort's files were staged"; fi
git -C "$outer" diff --cached --quiet || fail "docs staging touched the outer repo's index"
assert_outer_untouched
ok "targeted staging leaves other efforts' files unstaged and the outer index untouched"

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
prior_promote="$(git -C "$outer" rev-parse "$docs_ref")"
git -C "$agent_docs" add adr design glossary.md
git -C "$agent_docs" diff --cached --quiet || git -C "$agent_docs" commit -qm "Promote durable knowledge from $slug"
git -C "$agent_docs" rm -r -q "dev/$slug"
git -C "$agent_docs" commit -qm "Close $slug"
git -C "$outer" show "$docs_ref:adr/0002-effort.md" | grep -q "Effort decision" || fail "accept did not promote the effort ADR"
git -C "$outer" show "$docs_ref:glossary.md" | grep -q cancellation || fail "accept did not promote the glossary term"
git -C "$outer" show "$docs_ref:design/combat/damage.md" | grep -q critical || fail "accept did not replace the durable design subject wholesale"
if git -C "$outer" show "$docs_ref:design/combat/damage.md" | grep -q Armour; then fail "accept left the prior durable design content behind"; fi
git -C "$outer" show "$docs_ref:design/magic/spell-cost.md" | grep -q mana || fail "accept did not promote the new design subject"
git -C "$outer" show "$docs_ref:design/economy/trade.md" | grep -q "listed prices" || fail "accept disturbed an unrelated durable design subject"
if git -C "$outer" ls-tree -r --name-only "$docs_ref" design | grep -q '^design/economy/currency.md$'; then fail "retired design subject still in the ref's tree"; fi
git -C "$outer" show "$prior_promote:design/economy/currency.md" | grep -q "only currency" || fail "retired design subject's prior version is missing from history"
[ ! -e "$agent_docs/dev/$slug" ] || fail "accepted effort directory still exists on disk"
if git -C "$outer" ls-tree -r --name-only "$docs_ref" | grep -q "^dev/$slug/"; then fail "accepted effort directory still in the ref's tree"; fi
git -C "$outer" show "$docs_ref:research/2026-01-01-topic.md" | grep -q "primary source" || fail "accept disturbed the durable research record"
ok "accept promotes durable knowledge and design subjects wholesale, retires listed subjects into history, and discards the directory"

# Abandon discards the directory whole; the citation grep catches dangling references.
abandoned_slug=discarded-feature
mkdir -p "$agent_docs/dev/$abandoned_slug/design/combat"
printf 'abandoned-term: a term we later dropped\n' > "$agent_docs/dev/$abandoned_slug/glossary.md"
printf '# Damage\n\nLast modified: 2026-03-01\n\nWeapons deal damage in whole points, split across targets.\n' > "$agent_docs/dev/$abandoned_slug/design/combat/damage.md"
printf '# Retired design subjects\n\n- economy/trade.md\n' > "$agent_docs/dev/$abandoned_slug/design/retired.md"
git -C "$agent_docs" add "dev/$abandoned_slug"
git -C "$agent_docs" commit -qm "Abandoned work"
design_before_abandon="$(git -C "$outer" ls-tree -r "$docs_ref" design)"
printf 'Cites dev/discarded-feature/glossary.md.\n' > "$agent_docs/dev/beta-feature/note.md"
if ! grep -rq "dev/$abandoned_slug" "$agent_docs/dev/beta-feature"; then fail "citation grep failed to find a dangling reference"; fi
git -C "$agent_docs" rm -r -q "dev/$abandoned_slug"
git -C "$agent_docs" commit -qm "Abandon $abandoned_slug"
[ ! -e "$agent_docs/dev/$abandoned_slug" ] || fail "abandoned effort directory still exists on disk"
if git -C "$outer" show "$docs_ref:glossary.md" | grep -q abandoned-term; then fail "abandoned glossary term reached the durable record"; fi
if git -C "$outer" show "$docs_ref:design/combat/damage.md" | grep -q "split across targets"; then fail "abandoned design draft reached the durable record"; fi
[ "$(git -C "$outer" ls-tree -r "$docs_ref" design)" = "$design_before_abandon" ] || fail "abandon left durable design changed"
git -C "$outer" show "$docs_ref:research/2026-01-01-topic.md" | grep -q "primary source" || fail "abandon disturbed the durable research record"
ok "abandon discards the directory and its design drafts, leaving durable design unchanged"

# Hygiene: a deleted checkout re-adds following the creation flow, without the seed.
ref_before_repair="$(git -C "$outer" rev-parse "$docs_ref")"
delete_checkout_and_readd re-add
[ -f "$agent_docs/glossary.md" ] || fail "the re-add did not restore the durable record files"
assert_outer_untouched
ok "a deleted checkout re-adds from the surviving ref without re-seeding"

# Hygiene: a clobbered HEAD symref is repaired; the stray ref stays as residue.
git -C "$agent_docs" checkout -q -b agent-docs/main
[ "$(git -C "$agent_docs" symbolic-ref HEAD)" = refs/heads/agent-docs/main ] || fail "the drift setup failed to attach HEAD to the stray branch"
if ! git -C "$outer" branch --list | grep -q 'agent-docs/main'; then fail "the stray branch is not visible in the outer branch list"; fi
git -C "$agent_docs" symbolic-ref HEAD "$docs_ref"
[ "$(git -C "$agent_docs" symbolic-ref HEAD)" = "$docs_ref" ] || fail "the symref repair failed"
git -C "$outer" rev-parse --verify -q refs/heads/agent-docs/main >/dev/null || fail "the stray ref did not survive the repair as visible residue"
assert_outer_untouched
ok "a clobbered symref is repaired and the stray ref remains under refs/heads as residue"

# Hygiene: a missing exclude entry is restored.
exclude="$(git -C "$outer" rev-parse --path-format=absolute --git-common-dir)/info/exclude"
grep -v -x '.agent-docs/' "$exclude" > "$exclude.tmp" && mv "$exclude.tmp" "$exclude"
git -C "$outer" status --porcelain | grep -q '\.agent-docs' || fail "removing the exclude entry did not expose the docs directory to status"
printf '.agent-docs/\n' >> "$exclude"
assert_outer_untouched
ok "a missing exclude entry is restored and hides the docs directory from status"

# Aggressive cleanup and recovery.
git -C "$outer" clean -qxdf
[ -e "$agent_docs" ] || fail "plain git clean -xdf removed the worktree link-protected checkout"
[ "$(git -C "$outer" rev-parse "$docs_ref")" = "$ref_before_repair" ] || fail "git clean -xdf moved the docs ref"
ok "plain git clean -xdf leaves the checkout in place and the refs surviving"
delete_checkout_and_readd rebuild
git -C "$outer" show "$docs_ref:research/2026-01-01-topic.md" | grep -q "primary source" || fail "recovery lost durable history"
[ -f "$agent_docs/design/combat/damage.md" ] || fail "recovery did not restore the durable record files"
[ -z "$(git -C "$agent_docs" status --porcelain)" ] || fail "the rebuilt checkout is not clean"
assert_outer_untouched
ok "recovery after checkout deletion rebuilds the checkout while refs survive"

# Degradation outside a repo: no files written.
outside="$fixture/outside"
mkdir -p "$outside"
if git -C "$outside" rev-parse --git-common-dir >/dev/null 2>&1; then fail "fixture directory unexpectedly is a repo"; fi
[ -z "$(ls -A "$outside")" ] || fail "files were written outside a repo"
ok "outside a repo nothing is written"

# Git present, no repo: init first, then Agent Docs can be created there.
nonrepo="$fixture/nonrepo"
mkdir -p "$nonrepo"
git -C "$nonrepo" init -q -b main
seed_docs_ref "$nonrepo"
add_docs_worktree "$nonrepo"
point_docs_head "$nonrepo/.agent-docs"
exclude_docs_dir "$nonrepo"
[ -f "$nonrepo/.agent-docs/.git" ] || fail "git init did not enable docs worktree creation"
[ "$(git -C "$nonrepo/.agent-docs" symbolic-ref HEAD)" = "$docs_ref" ] || fail "creation in a fresh repo did not produce the symref"
ok "a Git-present non-repo is initialized before Agent Docs"

# No transfer or promotion ran without a request.
[ -z "$(git -C "$outer" remote -v)" ] || fail "fixture configured a remote without a request"
[ "$(git -C "$outer" ls-files)" = "README.md" ] || fail "the outer repo's tracked tree changed"
assert_outer_untouched
ok "no transfer or promotion ran without an explicit request"
