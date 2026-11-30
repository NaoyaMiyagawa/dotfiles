#!/usr/bin/env bash
# Self-check for prefer-rg-fd.sh and no-poll-loops.sh.
#
# Both hooks deny tool calls, so a wrong case costs every agent a wasted
# round trip (too strict) or lets a turn-blocking loop through (too loose).
#
# Flow:
#   1. Feed each sample PreToolUse payload to a hook.
#   2. Compare "deny" or "pass" with the expectation.
#   3. Print the result.
#
# A zero exit proves every sample got the expected decision.

dir="$(dirname "$0")"
failures=0

# Runs one hook on a JSON payload and records a failure if the decision differs.
check() {
  local expected="$1" hook="$2" payload="$3" actual=pass
  if printf '%s' "$payload" | "$dir/$hook" | grep -q '"deny"'; then
    actual=deny
  fi
  if [[ $actual != "$expected" ]]; then
    echo "FAIL $hook expected $expected, got $actual: $payload"
    failures=$((failures + 1))
  fi
}

# Wraps a command string as a foreground Bash payload.
bash_call() {
  jq -n --arg c "$1" '{tool_name: "Bash", tool_input: {command: $c}}'
}

# 1-2. Feed each sample to a hook and compare with the expectation.
check deny prefer-rg-fd.sh "$(bash_call 'grep -rn "foo" src')"
check deny prefer-rg-fd.sh "$(bash_call 'ls && grep -R foo .')"
check deny prefer-rg-fd.sh "$(bash_call 'find . -name "*.ts"')"
check pass prefer-rg-fd.sh "$(bash_call 'grep -n "getRest" -A40 src/client.ts | head')"
check pass prefer-rg-fd.sh "$(bash_call 'ps aux | grep -r node')"
check pass prefer-rg-fd.sh "$(bash_call "docker compose exec -T app sh -c 'grep -rn x vendor; find . -name y'")"
check pass prefer-rg-fd.sh "$(bash_call 'git commit -m "use grep -r here; find . -name x"')"

loop='until rg -q "^done$" e2e.log; do sleep 10; done; tail -n 30 e2e.log'
check deny no-poll-loops.sh "$(bash_call "$loop")"
check pass no-poll-loops.sh "$(jq -n --arg c "$loop" '{tool_name: "Bash", tool_input: {command: $c, run_in_background: true}}')"
check pass no-poll-loops.sh "$(jq -n --arg c "$loop" '{tool_name: "Monitor", tool_input: {command: $c, description: "e2e", timeout_ms: 60000}}')"
check pass no-poll-loops.sh "$(bash_call 'sleep 1; echo done')"

# 3. Print the result.
echo "--------- Result ---------"
if [[ $failures -gt 0 ]]; then
  echo "$failures failed"
  exit 1
fi
echo "all passed"
