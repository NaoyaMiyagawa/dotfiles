#!/usr/bin/env bash
# Self-check for ask-risky-rm.sh.
#
# The hook decides whether a delete prompts the user, so a wrong case either
# brings the prompts back or lets a home-directory delete through unasked.
#
# Flow:
#   1. Feed each sample command to the hook as a PreToolUse payload.
#   2. Compare "asked" or "silent" with the expectation.
#   3. Print the result.
#
# A zero exit proves every sample got the expected decision.

hook="$(dirname "$0")/ask-risky-rm.sh"
project=/Users/me/proj
failures=0

# Runs the hook on one command and records a failure if the decision differs.
check() {
  local expected="$1" cwd="$2" cmd="$3" actual=silent
  if jq -n --arg c "$cmd" --arg d "$cwd" '{cwd: $d, tool_input: {command: $c}}' | "$hook" | grep -q '"ask"'; then
    actual=ask
  fi
  if [[ $actual != "$expected" ]]; then
    echo "FAIL expected $expected, got $actual: $cmd"
    failures=$((failures + 1))
  fi
}

# 1-2. Feed each sample to the hook and compare with the expectation.
check silent "$project" 'rm -rf test-results'
check silent "$project" 'rm -rf /private/tmp/claude-501/probe215'
check silent "$project" 'cd e2e && rm -rf __screenshots__ 2>/dev/null; echo done'
check silent "$project" 'rtk rm -fr "/tmp/after"'
check silent "$project" "rm -rf $project/node_modules/.cache"
check silent "$project" 'rm -rf /Users/me/.t3/worktrees/proj/feature-x'
check silent "$project" 'rm -rf $S/ud'
check silent "$project" 'rm notes.txt ~/old.txt'
check silent "$project" "git commit -m 'drop rm -rf ~/x from the script'"
check ask "$project" 'rm -rf ~/Library/Caches/com.spotify.client'
check ask "$project" 'ls && rm -rf "$HOME/.serena"'
check ask "$project" 'rm -rf /Users/me/other-repo/node_modules'
check ask "$project" 'rm -rf /tmp/../etc'
check ask "$project" 'sudo rm -r -f /'
check ask "$project" 'rm -rf *'
check ask "$HOME" 'rm -rf Documents'

# 3. Print the result.
echo "--------- Result ---------"
if [[ $failures -gt 0 ]]; then
  echo "$failures failed"
  exit 1
fi
echo "all passed"
