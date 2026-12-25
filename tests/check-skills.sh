#!/usr/bin/env bash
# Checks that every skill has a matching name, a description and a README entry.
cd "$(dirname "$0")/.." || exit 1
failed=0
count=0

fail() {
  echo "FAIL $1"
  failed=1
}

for dir in skills/*/; do
  [ -d "$dir" ] || continue
  count=$((count + 1))
  name=$(basename "$dir")
  file="${dir}SKILL.md"

  if [ ! -f "$file" ]; then
    fail "$name: SKILL.md is missing"
    continue
  fi

  frontmatter=$(awk 'NR == 1 && $0 != "---" { exit } NR > 1 && $0 == "---" { exit } NR > 1' "$file")
  grep -qx "name: $name" <<<"$frontmatter" || fail "$name: 'name' must match the folder name"
  grep -q '^description: .' <<<"$frontmatter" || fail "$name: 'description' is missing"
  grep -qF "/munafhajir-skills:$name" README.md || fail "$name: not listed in README.md"
done

[ "$failed" -eq 0 ] && echo "OK $count skill(s) checked"
exit "$failed"
