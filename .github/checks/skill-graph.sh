#!/usr/bin/env bash
# Static checks over the skill graph: names, adapters, roster, references.
# Complements inner-repo-mechanics.sh, which pins the Agent Docs git mechanics.
set -u
cd "$(git rev-parse --show-toplevel)"
fail=0
note() { echo "FAIL - $1"; fail=$((fail + 1)); }

# 1. Every skill directory carries a SKILL.md whose name matches the directory.
for dir in skills/*/; do
  name=$(basename "$dir")
  [ -f "$dir/SKILL.md" ] || { note "SKILL.md missing for $name"; continue; }
  frontmatter_name=$(sed -n '2s/^name: *//p' "$dir/SKILL.md")
  [ "$frontmatter_name" = "$name" ] || note "frontmatter name '$frontmatter_name' != directory '$name'"
done

# 2. Every skill carries an adapter; none forbids implicit invocation.
for dir in skills/*/; do
  name=$(basename "$dir")
  [ -f "$dir/agents/openai.yaml" ] || note "openai.yaml missing for $name"
done
grep -rq 'allow_implicit_invocation: false' skills && note "stale allow_implicit_invocation: false found"

# 3. The README roster equals the skill directories.
roster=$(sed -n 's/^[-*] \(Engineering\|Productivity\): //p' README.md | sed 's/[ `]//g' | tr ',' '\n' | sed '/^$/d' | sort)
actual=$(find skills -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort)
if [ "$roster" != "$actual" ]; then
  note "README roster differs from skill directories"
  diff <(printf '%s\n' "$roster") <(printf '%s\n' "$actual") | sed 's/^/  /'
fi

# 4. Every "Skill tool with X" reference resolves to a skill directory.
refs=$(grep -rhoE 'Skill tool with [`"'"'"']?[a-z0-9-]+' skills --include='*.md' | grep -oE '[a-z0-9-]+$' | sort -u)
unknown=$(printf '%s\n' "$refs" | while read -r ref; do
  [ -n "$ref" ] && [ ! -d "skills/$ref" ] && echo "  $ref"
done)
if [ -n "$unknown" ]; then
  note "unresolved skill references:"
  echo "$unknown"
fi

if [ "$fail" -eq 0 ]; then echo "skill graph: all checks pass"; fi
exit "$fail"
