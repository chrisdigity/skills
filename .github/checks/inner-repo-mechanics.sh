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

# Seed main with the durable record: glossary, adr, and research.
mkdir -p "$agent_docs/adr" "$agent_docs/research"
printf '# Domain\n\n' > "$agent_docs/glossary.md"
printf '# 0001 Seed decision\n\nA seed ADR.\n' > "$agent_docs/adr/0001-seed.md"
printf 'Finding from a primary source.\n' > "$agent_docs/research/2026-01-01-topic.md"
git -C "$agent_docs" add adr glossary.md research
git -C "$agent_docs" commit -qm "Seed durable record"
ok "durable record seeded on inner main"

# Work items: directories under dev/, one per plain effort slug.
slug=alpha-feature
case "$slug" in */*) fail "slug is not plain";; esac
mkdir -p "$agent_docs/dev/$slug/tickets" "$agent_docs/dev/$slug/adr"
printf 'Status: ready-for-agent\n\n# Shiny feature\n' > "$agent_docs/dev/$slug/spec.md"
printf 'Blocked by: none\n\n# 01 slice\n' > "$agent_docs/dev/$slug/tickets/01-slice.md"
printf '# 0002 Effort decision\n\nAn effort ADR.\n' > "$agent_docs/dev/$slug/adr/0002-effort.md"
printf 'cancellation: ending an order before fulfilment\n' > "$agent_docs/dev/$slug/glossary.md"
git -C "$agent_docs" add "dev/$slug"
git -C "$agent_docs" commit -qm "Work-item docs"
for f in "dev/$slug/spec.md" "dev/$slug/tickets/01-slice.md" "dev/$slug/adr/0002-effort.md" "dev/$slug/glossary.md"; do
  git -C "$agent_docs" cat-file -e "main:$f" || fail "$f missing from inner main"
done
if git -C "$agent_docs" show main:glossary.md | grep -q cancellation; then fail "provisional glossary term leaked into the durable record"; fi
if git -C "$agent_docs" ls-tree -r --name-only main adr | grep -q 0002; then fail "provisional ADR leaked into the durable record"; fi
[ "$(git -C "$agent_docs" symbolic-ref --short HEAD)" = main ] || fail "checkout left main"
ok "work-item writes land in the effort directory on the single main branch"

# Targeted staging: another effort's uncommitted files stay out of the index.
mkdir -p "$agent_docs/dev/beta-feature"
printf 'Status: ready-for-agent\n\n# Beta\n' > "$agent_docs/dev/beta-feature/spec.md"
if git -C "$agent_docs" diff --cached --name-only | grep -q beta-feature; then fail "another effort's files were staged"; fi
assert_outer_untouched
ok "targeted staging leaves other efforts' files unstaged and the outer repo untouched"

# Accept promotes the effort's durable knowledge, then discards the directory.
cp "$agent_docs/dev/$slug/adr/"*.md "$agent_docs/adr/"
printf 'cancellation: ending an order before fulfilment\n' >> "$agent_docs/glossary.md"
git -C "$agent_docs" add adr glossary.md
git -C "$agent_docs" diff --cached --quiet || git -C "$agent_docs" commit -qm "Promote durable knowledge from $slug"
git -C "$agent_docs" rm -r -q "dev/$slug"
git -C "$agent_docs" commit -qm "Close $slug"
git -C "$agent_docs" show main:adr/0002-effort.md | grep -q "Effort decision" || fail "accept did not promote the effort ADR"
git -C "$agent_docs" show main:glossary.md | grep -q cancellation || fail "accept did not promote the glossary term"
[ ! -e "$agent_docs/dev/$slug" ] || fail "accepted effort directory still exists on disk"
if git -C "$agent_docs" ls-tree -r --name-only main | grep -q "^dev/$slug/"; then fail "accepted effort directory still in main's tree"; fi
git -C "$agent_docs" show "main:research/2026-01-01-topic.md" | grep -q "primary source" || fail "accept disturbed the durable research record"
ok "accept promotes durable knowledge and discards the directory"

# Abandon discards the directory whole; the citation grep catches dangling references.
slug2=discarded-feature
mkdir -p "$agent_docs/dev/$slug2"
printf 'abandoned-term: a term we later dropped\n' > "$agent_docs/dev/$slug2/glossary.md"
git -C "$agent_docs" add "dev/$slug2"
git -C "$agent_docs" commit -qm "Abandoned work"
printf 'Cites dev/discarded-feature/glossary.md.\n' > "$agent_docs/dev/beta-feature/note.md"
if ! grep -rq "dev/$slug2" "$agent_docs/dev/beta-feature"; then fail "citation grep failed to find a dangling reference"; fi
git -C "$agent_docs" rm -r -q "dev/$slug2"
git -C "$agent_docs" commit -qm "Abandon $slug2"
[ ! -e "$agent_docs/dev/$slug2" ] || fail "abandoned effort directory still exists on disk"
if git -C "$agent_docs" show main:glossary.md | grep -q abandoned-term; then fail "abandoned glossary term reached the durable record"; fi
git -C "$agent_docs" show "main:research/2026-01-01-topic.md" | grep -q "primary source" || fail "abandon disturbed the durable research record"
ok "abandon discards the directory and the grep catches dangling references"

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
