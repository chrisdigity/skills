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

# 5. Every relative Markdown reference in a skill file resolves to a file.
# Fenced code blocks, inline code, and placeholder targets are ignored.
is_placeholder() {
  case "$1" in
    *'<'*|*'>'*|*'{'*|*'}'*|*'$'*|*'*'*|*'...'*) return 0 ;;
    *) return 1 ;;
  esac
}

normalize_ref() {
  printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | sed 's/^[[:space:]]*//; s/[[:space:]]*$//'
}

check_ref_target() {
  local dir=$1 file=$2 target=$3 inner rest after path
  case "$target" in
    ''|'#'*|http://*|https://*|mailto:*|'/'*) return 0 ;;
  esac
  if [ "${target#<}" != "$target" ]; then
    rest=${target#'<'}
    case "$rest" in
      *'>'*) ;;
      *) return 0 ;;
    esac
    inner=${rest%%'>'*}
    after=${rest#*'>'}
    case "$after" in
      ''|' '*|$'\t'*) ;;
      *) return 0 ;;
    esac
    is_placeholder "$inner" && return 0
    target=$inner
  else
    target=${target%%[[:space:]]*}
    is_placeholder "$target" && return 0
  fi
  path=${target%%#*}
  [ -n "$path" ] || return 0
  case "/$path/" in
    */NN/*|*/NN-*) return 0 ;;
  esac
  [ -e "$dir/$path" ] || echo "  $file -> $target"
}

dangling=$(find skills -type f -name '*.md' | while read -r file; do
  dir=$(dirname "$file")
  body=$(awk '
    {
      line = $0
      if (line ~ /^[[:space:]]*(```|~~~)/) { fence = !fence; next }
      if (fence) next
      while (match(line, /`[^`]*`/)) {
        line = substr(line, 1, RSTART - 1) substr(line, RSTART + RLENGTH)
      }
      print line
    }
  ' "$file")

  # Inline links: [text](target)
  while IFS= read -r target; do
    [ -n "$target" ] && check_ref_target "$dir" "$file" "$target"
  done < <(printf '%s\n' "$body" | grep -oE '\]\([^)]*\)' | sed 's/^](//; s/)$//')

  # Link definitions: [id]: target, excluding footnote definitions [^id]: text
  declare -A ref_defs=()
  while IFS=$'\t' read -r label target; do
    [ -n "$label" ] || continue
    norm=$(normalize_ref "$label")
    ref_defs["$norm"]="$target"
    check_ref_target "$dir" "$file" "$target"
  done < <(printf '%s\n' "$body" | awk '
    {
      line = $0
      if (line ~ /^[[:space:]]*\[[^]]+\]:[[:space:]]*/ && line !~ /^[[:space:]]*\[\^/) {
        label = line
        sub(/^[[:space:]]*\[/, "", label)
        sub(/\]:.*/, "", label)
        target = line
        sub(/^[[:space:]]*\[[^]]+\]:[[:space:]]*/, "", target)
        print label "\t" target
      }
    }
  ')

  # Reference-style links: [text][id] and [text][]
  while IFS= read -r ref; do
    [ -n "$ref" ] || continue
    inner=${ref#\[}
    text=${inner%%\]\[*}
    id=${inner#*\]\[}
    id=${id%]}
    [ -n "$id" ] || id=$text
    norm=$(normalize_ref "$id")
    if [ -z "${ref_defs[$norm]+x}" ]; then
      echo "  $file -> unresolved reference [$id]"
    fi
  done < <(printf '%s\n' "$body" | grep -oE '\[[^]]+\]\[[^]]*\]')
done)
if [ -n "$dangling" ]; then
  note "dangling relative Markdown references:"
  echo "$dangling"
fi

if [ "$fail" -eq 0 ]; then echo "skill graph: all checks pass"; fi
exit "$fail"
