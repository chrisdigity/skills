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

# Seed main with the durable record: glossary and adr.
mkdir -p "$agent_docs/adr"
printf '# Domain\n\n' > "$agent_docs/glossary.md"
printf '# 0001 Seed decision\n\nA seed ADR.\n' > "$agent_docs/adr/0001-seed.md"
git -C "$agent_docs" add -A
git -C "$agent_docs" commit -qm "Seed durable record"
main_commit="$(git -C "$agent_docs" rev-parse main^{commit})"
ok "durable record seeded on inner main"

# Work items: unique plain slug forked from main, and an explicit parent fork.
slug=alpha-feature
git -C "$agent_docs" branch "$slug" main
assert_forked_from "$slug" main
case "$slug" in */*) fail "slug is not plain";; esac
git -C "$agent_docs" branch beta-feature "$slug"
assert_forked_from beta-feature "$slug"
ok "slug and parent branches fork from the named base"

# Single checkout: switch to the slug and write work-item docs on that branch.
git -C "$agent_docs" switch "$slug"
[ "$(git -C "$agent_docs" symbolic-ref --short HEAD)" = "$slug" ] || fail "checkout is not on the slug branch"
mkdir -p "$agent_docs/dev/$slug/tickets" "$agent_docs/dev/$slug/research"
printf 'Status: ready-for-agent\n\n# Shiny feature\n' > "$agent_docs/dev/$slug/spec.md"
printf 'Blocked by: none\n\n# 01 slice\n' > "$agent_docs/dev/$slug/tickets/01-slice.md"
printf 'Finding from a primary source.\n' > "$agent_docs/dev/$slug/research/topic.md"
git -C "$agent_docs" add -A
git -C "$agent_docs" commit -qm "Work-item docs"
git -C "$agent_docs" cat-file -e "$slug:dev/$slug/spec.md" || fail "spec missing from its branch"
git -C "$agent_docs" cat-file -e "$slug:dev/$slug/tickets/01-slice.md" || fail "ticket missing from its branch"
if git -C "$agent_docs" cat-file -e "main:dev/$slug/spec.md" 2>/dev/null; then fail "work-item write leaked onto inner main"; fi
ok "work-item writes land on the associated branch through the single checkout"

# A glossary edit on the branch stays provisional until accept.
printf 'cancellation: ending an order before fulfilment\n' >> "$agent_docs/glossary.md"
git -C "$agent_docs" add -A
git -C "$agent_docs" commit -qm "Provisional glossary edit"
if git -C "$agent_docs" show main:glossary.md | grep -q cancellation; then fail "provisional glossary edit reached main"; fi
ok "glossary edits stay on the work branch until accept"

# Explicit targeting leaves the outer repo and inner main untouched.
assert_outer_untouched
[ -z "$(git -C "$outer" branch --list "$slug")" ] || fail "inner branch leaked into the outer repo"
[ "$(git -C "$agent_docs" rev-parse main^{commit})" = "$main_commit" ] || fail "inner main moved without an accept"
ok "explicit targeting leaves the outer repo clean and inner main stable"

# Accept promotes durable knowledge, discards the rest, and deletes the branch.
git -C "$agent_docs" switch main
git -C "$agent_docs" checkout "$slug" -- glossary.md adr/
git -C "$agent_docs" diff --cached --quiet || git -C "$agent_docs" commit -qm "Promote durable knowledge from $slug"
git -C "$agent_docs" show main:glossary.md | grep -q cancellation || fail "accept did not promote the glossary edit"
if git -C "$agent_docs" cat-file -e "main:dev/$slug/spec.md" 2>/dev/null; then fail "accept promoted disposable work-item state"; fi
git -C "$agent_docs" branch -D "$slug" >/dev/null
[ "$(git -C "$agent_docs" branch --list "$slug")" = "" ] || fail "accepted work-item branch still exists"
ok "accept promotes durable knowledge and discards the rest"

# Abandon discards everything: durable edits and work-item state both go.
slug2=discarded-feature
git -C "$agent_docs" branch "$slug2" main
git -C "$agent_docs" switch "$slug2"
mkdir -p "$agent_docs/dev/$slug2"
printf 'abandoned-term: a term we later dropped\n' >> "$agent_docs/glossary.md"
printf 'Status: ready-for-agent\n\n# Discarded\n' > "$agent_docs/dev/$slug2/spec.md"
git -C "$agent_docs" add -A
git -C "$agent_docs" commit -qm "Abandoned work"
git -C "$agent_docs" switch main
git -C "$agent_docs" branch -D "$slug2" >/dev/null
[ "$(git -C "$agent_docs" branch --list "$slug2")" = "" ] || fail "abandoned branch still exists"
if git -C "$agent_docs" show main:glossary.md | grep -q abandoned-term; then fail "abandoned glossary edit reached main"; fi
ok "abandon discards the branch and leaves main untouched"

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
