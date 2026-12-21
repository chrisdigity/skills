#!/usr/bin/env bash
# Shared fixture setup for the Agent Docs mechanics checks.
# Source this from a check script; it defines fail, ok, and the fixture paths.
# The check script performs the creation, hygiene, and recovery flows itself.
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

# The storage contract's one checkout and one ref.
agent_docs="$outer/.agent-docs"
docs_ref=refs/agent-docs/main

# Shared assertion: the outer repo stays untouched.
assert_outer_untouched() {
  [ -z "$(git -C "$outer" status --porcelain)" ] || fail "outer repo tracked tree became dirty"
  [ "$(git -C "$outer" rev-parse HEAD)" = "$outer_head" ] || fail "outer repo HEAD moved"
}
