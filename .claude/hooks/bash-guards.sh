#!/bin/bash
# PreToolUse hook on Bash: fast-path dispatcher for all Bash command guards.
#
# Running four separate Bash PreToolUse hooks spawned four shells and 20+ jq/awk/sed
# subprocesses (~114ms) on every command, including routine calls like `git status`
# or `rg`. Most commands contain none of the guarded keywords, so this dispatcher
# reads stdin with a builtin (~3ms, zero forks) and invokes only matching modular
# guard scripts.
#
# Flow:
#   1. Read the PreToolUse JSON payload once from stdin and bail if no guarded
#      keyword appears anywhere in the payload.
#   2. Run matching denial guards first (no-poll-loops, prefer-python3, prefer-rg-fd)
#      so a denial always wins over an ask prompt.
#   3. Run the risky-rm ask guard last when `rm` appears.
#
# Exit is always 0. Empty stdout means allow/defer; JSON stdout denies or asks.

# 1. Read payload once without forking `cat` and fast-exit when no guarded keyword appears.
IFS= read -rd '' input || true
case "$input" in
  *sleep* | *python* | *grep* | *find* | *rm*) ;;
  *) exit 0 ;;
esac

dir="${BASH_SOURCE[0]%/*}"

# Runs one modular guard script and exits immediately if it emits a decision.
run_guard() {
  local out
  out=$("$dir/$1" <<<"$input")
  if [[ -n $out ]]; then
    printf '%s\n' "$out"
    exit 0
  fi
}

# 2. Denial guards run first so denials win over ask prompts.
[[ $input == *sleep* ]] && run_guard no-poll-loops.sh
[[ $input == *python* ]] && run_guard prefer-python3.sh
[[ $input == *grep* || $input == *find* ]] && run_guard prefer-rg-fd.sh

# 3. Ask guard runs last.
[[ $input == *rm* ]] && run_guard ask-risky-rm.sh

exit 0
