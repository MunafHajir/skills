#!/usr/bin/env bash
# Runs after a git command in Claude Code. If the command created a commit that
# could be better, shows the user up to two notices. It never blocks anything,
# never changes a repository and never uses the network.
#
# Settings (environment variables):
#   MUNAFHAJIR_COMMIT_NOTICE     "off" disables notices
#   MUNAFHAJIR_COMMIT_MAX_FILES  default 10
#   MUNAFHAJIR_COMMIT_MAX_LINES  default 400
#   MUNAFHAJIR_COMMIT_MAX_TITLE  default 72
#   MUNAFHAJIR_COMMIT_FORMAT     "auto" (default), "conventional" or "any"
#   MUNAFHAJIR_COMMIT_PROTECTED  default "main master"; "none" disables
#
# Works with Bash 3.2, the version macOS ships.

# Read all input first, so that the sender never writes to a closed pipe.
input=$(cat)
[ "${MUNAFHAJIR_COMMIT_NOTICE:-on}" = "off" ] && exit 0
case "$input" in *commit*) ;; *) exit 0 ;; esac

number_or() { case "$1" in '' | *[!0-9]*) echo "$2" ;; *) echo "$1" ;; esac; }

max_files=$(number_or "${MUNAFHAJIR_COMMIT_MAX_FILES:-}" 10)
max_lines=$(number_or "${MUNAFHAJIR_COMMIT_MAX_LINES:-}" 400)
max_title=$(number_or "${MUNAFHAJIR_COMMIT_MAX_TITLE:-}" 72)
format=${MUNAFHAJIR_COMMIT_FORMAT:-auto}
protected=${MUNAFHAJIR_COMMIT_PROTECTED:-main master}

conventional='^(feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert)(\([^)]+\))?!?: .+'

# Like head -n, but reads to the end. Where SIGPIPE is ignored, closing a pipe
# early makes the writing side print errors.
first() { awk -v max="$1" 'NR <= max'; }

# Prints the first string value of a JSON key, unescaped enough for paths.
json_string() {
  printf '%s' "$input" |
    grep -oE "\"$1\"[[:space:]]*:[[:space:]]*\"([^\"\\\\]|\\\\.)*\"" |
    first 1 |
    sed -E 's/^"[^"]*"[[:space:]]*:[[:space:]]*"//; s/"$//; s/\\n/ ; /g; s/\\(["\\\/])/\1/g'
}

cwd=$(json_string cwd)
command=$(json_string command)
if [ -n "$cwd" ]; then cd "$cwd" 2>/dev/null || exit 0; fi

# Claude often runs `cd project && git commit` or `git -C project commit` from
# a parent folder, so look in those folders as well as the current one.
candidate_dirs() {
  printf '%s\n' "$command" |
    grep -oE "(^|[[:space:];&|(])(cd|Set-Location|-C)[[:space:]]+(\"[^\"]+\"|'[^']+'|[^[:space:];&|)]+)" |
    sed -E "s/^[[:space:];&|(]*(cd|Set-Location|-C)[[:space:]]+//; s/^[\"']//; s/[\"']\$//" |
    while IFS= read -r dir; do
      case "$dir" in "~"*) dir="$HOME${dir#\~}" ;; esac
      printf '%s\n' "$dir"
    done
  echo .
}

# Only commits made while this command ran count, plus time to start the hook.
duration=$(printf '%s' "$input" | grep -oE '"duration_ms"[[:space:]]*:[[:space:]]*[0-9]+' | tail -n 1 | grep -oE '[0-9]+$')
if [ -n "$duration" ]; then window=$((duration / 1000 + 15)); else window=120; fi
since=$(($(date +%s) - window))

state_dir=${CLAUDE_PLUGIN_DATA:-${TMPDIR:-/tmp}/munafhajir-skills}
seen_file="$state_dir/noticed-commits"
mkdir -p "$state_dir" 2>/dev/null

# Prints the hashes of commits just created in the current repository, oldest first.
new_commits() {
  git log -g -10 --date=unix --format='%H %gd %gs' HEAD 2>/dev/null |
    while read -r sha when subject; do
      when=${when#*\{}
      when=${when%\}}
      case "$when" in '' | *[!0-9]*) continue ;; esac
      [ "$when" -ge "$since" ] || break
      case "$subject" in "commit (merge)"*) continue ;; commit*) ;; *) continue ;; esac
      grep -qx "$sha" "$seen_file" 2>/dev/null || echo "$sha"
    done | awk '{ line[NR] = $0 } END { for (i = NR; i > 0; i--) print line[i] }'
}

# Succeeds when this commit should use Conventional Commits.
expects_conventional() {
  case "$format" in conventional) return 0 ;; any) return 1 ;; esac
  local history total matching
  history=$(git log -30 --no-merges --format=%s "$1^" 2>/dev/null)
  [ -n "$history" ] || return 0
  total=$(printf '%s\n' "$history" | wc -l)
  [ "$total" -lt 5 ] && return 0
  matching=$(printf '%s\n' "$history" | grep -cE "$conventional")
  [ $((matching * 2)) -ge "$total" ]
}

is_vague() {
  printf '%s\n' "$1" | tr '[:upper:]' '[:lower:]' |
    sed -E 's/^[a-z]+(\([^)]*\))?!?:[[:space:]]*//; s/[[:space:].!]+$//' |
    grep -qxE '(wip|misc|stuff|temp|tmp|test|asdf|done|final|work|progress|commit|save|cleanup|refactor|((some|more|minor|small|quick|various) )?(fix|fixes|fixed|bugfix|change|changes|update|updates|updated|edit|edits|tweak|tweaks|improvements)( (the )?(it|bug|bugs|issue|issues|code|file|files|stuff|things|changes))?)'
}

# Prints notices for one commit, most serious first.
review() {
  local sha=$1 title branch secret stats files lines
  title=$(git log -1 --format=%s "$sha")

  secret=$(git diff-tree --root --no-commit-id --name-only --diff-filter=d -r "$sha" |
    grep -iE '(^|/)(\.env(\.[^/]+)?|\.netrc|id_(rsa|dsa|ecdsa|ed25519)|credentials\.json|service-account[^/]*\.json|[^/]+\.(pem|key|p12|pfx|jks|keystore))$' |
    grep -viE '\.(example|sample|template|dist)$' | first 1)
  [ -n "$secret" ] &&
    echo "$secret may contain secrets. If it does, remove it from the commit before pushing. If it's already pushed, replace those secrets."

  branch=$(git symbolic-ref --quiet --short HEAD)
  if [ -n "$branch" ] && git rev-parse --verify --quiet "$sha^" >/dev/null; then
    case " $protected " in
      *" $branch "*) echo "Committed directly to $branch. Next time, start a branch: git switch -c feat/short-name" ;;
    esac
  fi

  stats=$(git diff-tree --root --no-commit-id --numstat -M -r "$sha" |
    grep -vE '(^|[/	])(package-lock\.json|npm-shrinkwrap\.json|yarn\.lock|pnpm-lock\.yaml|bun\.lockb?|composer\.lock|Gemfile\.lock|Cargo\.lock|poetry\.lock|uv\.lock|Pipfile\.lock|go\.sum)$' |
    awk '{ files++; lines += $1 + $2 } END { print files + 0, lines + 0 }')
  files=${stats% *}
  lines=${stats#* }
  if [ "$files" -gt "$max_files" ] || [ "$lines" -gt "$max_lines" ]; then
    echo "Large commit ($files files, $lines lines). Smaller commits, one per purpose, are easier to review and undo."
  fi

  case "$title" in "fixup! "* | "squash! "* | "amend! "* | "Revert "* | "Merge "*) return ;; esac

  if is_vague "$title"; then
    echo "The title is vague. Say what changed, such as: fix(login): reject expired tokens"
  elif [ "${#title}" -gt "$max_title" ]; then
    echo "The title is ${#title} characters. Keep it under $max_title and move details to the description."
  elif expects_conventional "$sha" && ! printf '%s\n' "$title" | grep -qE "$conventional"; then
    echo "The title doesn't follow Conventional Commits, such as: feat(cart): add discount codes"
  fi
}

message=""
while IFS= read -r dir; do
  shas=$(cd "$dir" 2>/dev/null && new_commits)
  [ -n "$shas" ] || continue
  cd "$dir" 2>/dev/null || continue
  cd "$(git rev-parse --show-toplevel 2>/dev/null)" 2>/dev/null || continue
  for sha in $shas; do
    echo "$sha" >>"$seen_file" 2>/dev/null
    notices=$(review "$sha" | first 2)
    [ -n "$notices" ] || continue
    short=$(git rev-parse --short "$sha")
    message="$message${message:+
}Commit tips for $short:
$(printf '%s\n' "$notices" | sed 's/^/  - /')"
  done
  break
done <<EOF
$(candidate_dirs)
EOF

if [ -f "$seen_file" ] && [ "$(wc -l <"$seen_file")" -gt 200 ]; then
  tail -n 100 "$seen_file" >"$seen_file.tmp" && mv "$seen_file.tmp" "$seen_file"
fi

[ -n "$message" ] || exit 0

escaped=$(printf '%s' "$message" | tr -d '\r' | tr '\t' ' ' | sed 's/\\/\\\\/g; s/"/\\"/g' |
  awk '{ printf "%s%s", (NR > 1 ? "\\n" : ""), $0 }')
printf '{"systemMessage":"%s"}\n' "$escaped"
