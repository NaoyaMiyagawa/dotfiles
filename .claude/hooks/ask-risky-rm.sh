#!/usr/bin/env bash
# PreToolUse hook on Bash: ask before a recursive `rm` that reaches outside
# throwaway locations.
#
# A blanket `Bash(rm -rf *)` ask rule prompted on every temp dir and test
# output an agent cleaned up, because ask rules cannot exclude paths. This
# hook prompts only when a target is provably outside the project, the temp
# dirs, and worktree dirs.
#
# Flow:
#   1. Read the command and the session's working directory from stdin.
#   2. Split the command into segments and find each `rm` with a recursive flag.
#   3. Ask the user if any target of that `rm` is risky.
#
# Exit is always 0. No output means "no opinion": the permission rules and
# the auto-mode classifier still judge the command.
#
# shortcut: targets held in variables (`rm -rf $dir`), fed by xargs, or
# reached after a `cd` are not resolved and fall through to the classifier.
# Resolve them here if one ever deletes something it should not.

# Targets like `*` must stay literal when the command is split into words.
set -f

# Prints the PreToolUse "ask" decision naming the target that triggered it.
ask_about() {
  jq -n --arg reason "Recursive rm on '$1', which is outside the project, temp, and worktree directories." '{
    hookSpecificOutput: {
      hookEventName: "PreToolUse",
      permissionDecision: "ask",
      permissionDecisionReason: $reason
    }
  }'
}

# Succeeds when deleting the target could destroy something outside the
# project, temp, and worktree directories. Unresolvable targets are not risky
# here; the classifier judges them.
is_risky_target() {
  case "$1" in
    / | . | ./ | '*' | './*' | '~'* | '$HOME'* | '${HOME}'* | .. | ../* | */../* | */..) return 0 ;;
    /tmp/?* | /private/tmp/?* | /var/folders/?* | /private/var/folders/?*) return 1 ;;
    */worktrees/?* | */.worktrees/?*) return 1 ;;
    '$'*) return 1 ;;
  esac

  # A session started in the home directory or `/` has no project to trust.
  if [[ -z $project_root ]]; then
    return 0
  fi

  case "$1" in
    "$project_root"/?*) return 1 ;;
    /*) return 0 ;;
  esac
  return 1
}

# 1. Read the command and the session's working directory from stdin.
input=$(cat)
[[ $input != *rm* ]] && exit 0

if ! command -v jq >/dev/null 2>&1; then
  exit 0
fi

cmd=$(jq -r '.tool_input.command // empty' <<<"$input")
[[ $cmd != *rm* ]] && exit 0

project_root=$(jq -r '.cwd // empty' <<<"$input")
if [[ $project_root == "$HOME" || $project_root == / ]]; then
  project_root=""
fi

# 2. Split the command into segments and find each `rm` with a recursive flag.
# Heredoc bodies and single-quoted spans are data, not commands, so they are
# dropped. Double quotes are removed but their content kept, because targets
# are often double-quoted.
body="${cmd%%<<*}"
stripped=$(printf '%s\n' "$body" | sed -E "s/'[^']*'//g; s/\"//g")

while IFS= read -r segment; do
  # shellcheck disable=SC2206
  tokens=($segment)
  i=0
  while [[ $i -lt ${#tokens[@]} ]]; do
    case "${tokens[$i]}" in
      *=* | sudo | time | nice | env | command | builtin | exec | rtk) i=$((i + 1)) ;;
      *) break ;;
    esac
  done
  case "${tokens[$i]:-}" in
    rm | */bin/rm) ;;
    *) continue ;;
  esac

  recursive=0
  risky_target=""
  for tok in "${tokens[@]:$((i + 1))}"; do
    case "$tok" in
      --recursive) recursive=1 ;;
      --* | *'>'*) ;;
      -*[rR]*) recursive=1 ;;
      -*) ;;
      *)
        if [[ -z $risky_target ]] && is_risky_target "$tok"; then
          risky_target="$tok"
        fi
        ;;
    esac
  done

  # 3. Ask the user if any target of that `rm` is risky.
  if [[ $recursive -eq 1 && -n $risky_target ]]; then
    ask_about "$risky_target"
    exit 0
  fi
done < <(printf '%s\n' "$stripped" | sed -E 's/(\&\&|\|\||;|\|)/\n/g')

exit 0
