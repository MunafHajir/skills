#!/usr/bin/env bash
# Tests hooks/commit-notice.sh against real, temporary git repositories.
# Each case has its own repository and data folder, so cases run in parallel.
# TEST_JOBS sets how many run at once (default 6).
hook="$(cd "$(dirname "$0")/.." && pwd)/hooks/commit-notice.sh"
# GitHub's Linux and macOS runners ignore SIGPIPE, so do the same everywhere.
trap '' PIPE
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export GIT_CONFIG_GLOBAL="$work/gitconfig" GIT_CONFIG_NOSYSTEM=1
git config --global user.name Test
git config --global user.email test@example.com
git config --global init.defaultBranch main
git config --global core.autocrlf false

run_hook() {
  printf '{"cwd":"%s","tool_name":"Bash","tool_input":{"command":"%s"},"tool_response":{},"duration_ms":50}' "$1" "$2" | bash "$hook"
}
notice() { run_hook "$repo" "git commit"; }
mark_seen() { git log --format=%H >>"$CLAUDE_PLUGIN_DATA/noticed-commits"; }
commit() {
  echo "$RANDOM" >>"${2:-file.txt}"
  git add -A && git commit -qm "$1"
}
expect() { case "$1" in *"$2"*) echo pass ;; *) echo "FAIL expected '$2', got: ${1:-<silent>}" ;; esac; }
silent() { expect "${1:-<none>}" "<none>"; }
count() { expect "$(grep -oF "$2" <<<"$1" | wc -l | tr -d ' ')" "$3"; }

case_good_commit() { commit "feat(cart): add discount codes"; silent "$(notice)"; }
case_vague_title() {
  commit "fix: update"
  out=$(notice)
  expect "$out" "title is vague"
  expect "$out" '{"systemMessage":"Commit tips for '
  silent "$(notice)" # the same commit is not repeated
}
case_specific_title() { commit "fix: update login redirect after logout"; silent "$(notice)"; }
case_long_title() { commit "feat: $(printf 'word %.0s' $(seq 1 20))"; expect "$(notice)" "Keep it under 72"; }
case_not_conventional() { commit "Add discount codes to cart"; expect "$(notice)" "Conventional Commits"; }
case_format_any() { commit "Add discount codes to cart"; silent "$(MUNAFHAJIR_COMMIT_FORMAT=any notice)"; }
case_repository_style() {
  for i in 1 2 3 4 5 6; do commit "Add part $i of the page"; done
  mark_seen
  commit "Add discount codes to cart"
  silent "$(notice)"
}
case_commit_to_main() { git switch -q main; commit "feat: add cart page"; expect "$(notice)" "directly to main"; }
case_protected_none() { git switch -q main; commit "feat: add cart page"; silent "$(MUNAFHAJIR_COMMIT_PROTECTED=none notice)"; }
case_first_commit() {
  repo="$repo/new" && mkdir "$repo" && cd "$repo" && git init -q
  commit "chore: start project"
  silent "$(notice)"
}
case_many_files() { for i in $(seq 1 12); do echo x >"f$i.txt"; done; commit "feat: add many files"; expect "$(notice)" "Large commit (13 files"; }
case_many_lines() { seq 1 500 >big.txt; commit "feat: add big file"; expect "$(notice)" "Large commit (2 files, 501 lines)"; }
case_custom_limit() { seq 1 500 >big.txt; commit "feat: add big file"; silent "$(MUNAFHAJIR_COMMIT_MAX_LINES=1000 notice)"; }
case_lockfiles() { mkdir web; seq 1 5000 >web/package-lock.json; seq 1 5000 >yarn.lock; commit "build: update dependencies"; silent "$(notice)"; }
case_secret() { commit "feat: add config" .env; expect "$(notice)" ".env may contain secrets"; }
case_example_env() { commit "docs: add example config" .env.example; silent "$(notice)"; }
case_two_most_serious() {
  git switch -q main; seq 1 500 >big.txt; commit "update" .env
  out=$(notice)
  expect "$out" "secrets"
  count "$out" '\n  - ' 2
}
case_cd_from_parent() { commit "wip"; expect "$(run_hook "$work" "cd \\\"$repo\\\" && git commit -m wip")" "vague"; }
case_git_c_from_parent() { commit "wip"; expect "$(run_hook "$work" "git -C '$repo' commit -m wip")" "vague"; }
case_two_commits() { commit "wip"; commit "stuff"; count "$(notice)" "Commit tips" 2; }
case_turned_off() { commit "wip"; silent "$(MUNAFHAJIR_COMMIT_NOTICE=off notice)"; }
case_other_command() { commit "wip"; silent "$(run_hook "$repo" "git status")"; }
case_outside_repository() { silent "$(run_hook "$work" "git commit")"; }
case_windows_path() {
  command -v cygpath >/dev/null || { echo pass; return; }
  commit "wip"
  expect "$(run_hook "$(cygpath -w "$repo" | sed 's/\\/\\\\/g')" "git commit")" "vague"
}

# Runs one case in a fresh repository with one commit, on a feature branch.
run_case() {
  repo="$work/$1/my repo"
  export CLAUDE_PLUGIN_DATA="$work/$1/data"
  mkdir -p "$repo" "$CLAUDE_PLUGIN_DATA" && cd "$repo" || return
  git init -q
  echo start >start.txt
  git add . && git commit -qm "chore: start project"
  git switch -qc feat/work
  mark_seen
  "$1"
}

cases=$(declare -F | awk '{ print $3 }' | grep '^case_')
running=0
for name in $cases; do
  run_case "$name" >"$work/$name.log" 2>&1 &
  running=$((running + 1))
  if [ "$running" -ge "${TEST_JOBS:-6}" ]; then wait; running=0; fi
done
wait

total=0
failed=0
for name in $cases; do
  total=$((total + 1))
  # A case passes when it printed at least one result and nothing else.
  if ! grep -q '^pass$' "$work/$name.log" || grep -qv '^pass$' "$work/$name.log"; then
    failed=$((failed + 1))
    echo "FAIL $name"
    grep -v '^pass$' "$work/$name.log" | sed 's/^/     /'
  fi
done
echo "$((total - failed)) of $total cases passed"
[ "$failed" -eq 0 ]
