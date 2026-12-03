#!/usr/bin/env bash
# Shared fixture setup for the Agent Docs inner-repo checks.
# Source this from a check script; it defines fail, ok, and the fixture paths.
# Observes only Git and filesystem state; never inspects skill prose.
set -eu

fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
ok() { printf 'ok: %s\n' "$*"; }

fixture="$(mktemp -d)"
trap 'rm -rf "$fixture"' EXIT

# Outer repo with one tracked file, so any leak into its tree is visible.
outer="$fixture/outer"
mkdir -p "$outer"
git -C "$outer" init -q -b main
git -C "$outer" config user.name Fixture
git -C "$outer" config user.email fixture@example.com
printf 'tracked\n' > "$outer/README.md"
git -C "$outer" add README.md
git -C "$outer" commit -qm seed
outer_head="$(git -C "$outer" rev-parse HEAD)"

# Standalone inner repo at the main gitdir, with an inner main fork point.
common="$(git -C "$outer" rev-parse --path-format=absolute --git-common-dir)"
agent_docs="$common/agent-docs"
git init -q -b main "$agent_docs"
git -C "$agent_docs" config user.name Fixture
git -C "$agent_docs" config user.email fixture@example.com
git -C "$agent_docs" commit -q --allow-empty -m "Initialize Agent Docs"
inner_init_commit="$(git -C "$agent_docs" rev-parse main^{commit})"

# Shared assertions: the outer repo stays untouched and branches fork cleanly.
assert_outer_untouched() {
  [ -z "$(git -C "$outer" status --porcelain)" ] || fail "outer repo tracked tree became dirty"
  [ "$(git -C "$outer" rev-parse HEAD)" = "$outer_head" ] || fail "outer repo HEAD moved"
}
assert_forked_from() {
  [ "$(git -C "$agent_docs" rev-parse "$1^{commit}")" = "$(git -C "$agent_docs" rev-parse "$2^{commit}")" ] || fail "$1 did not fork from $2"
}
