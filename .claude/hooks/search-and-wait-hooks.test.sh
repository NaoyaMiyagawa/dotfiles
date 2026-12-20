#!/usr/bin/env bash
# Self-check for prefer-rg-fd.sh, prefer-python3.sh, no-poll-loops.sh, and bash-guards.sh.
#
# These hooks guard every Bash tool call, so a wrong case either wastes an agent
# round trip (too strict) or lets a blocked pattern through (too loose).
#
# Flow:
#   1. Feed each sample PreToolUse payload to the individual hooks and bash-guards.sh.
#   2. Compare "deny", "ask", or "pass" with the expectation.
#   3. Print the result.
#
# A zero exit proves every sample got the expected decision.

dir="$(dirname "$0")"
failures=0

# Runs one hook on a JSON payload and records a failure if the decision differs.
check() {
  local expected="$1" hook="$2" payload="$3" actual=pass out
  out=$(printf '%s' "$payload" | "$dir/$hook")
  if grep -q '"deny"' <<<"$out"; then
    actual=deny
  elif grep -q '"ask"' <<<"$out"; then
    actual=ask
  fi
  if [[ $actual != "$expected" ]]; then
    echo "FAIL $hook expected $expected, got $actual: $payload"
    failures=$((failures + 1))
  fi
}

# Wraps a command string as a foreground Bash payload.
bash_call() {
  jq -n --arg c "$1" '{cwd: "/Users/me/proj", tool_name: "Bash", tool_input: {command: $c}}'
}

# 1-2. Feed each sample to the modular hooks and the unified bash-guards dispatcher.
for h in prefer-rg-fd.sh bash-guards.sh; do
  check deny "$h" "$(bash_call 'grep -rn "foo" src')"
  check deny "$h" "$(bash_call 'rtk grep -rn "foo" src')"
  check deny "$h" "$(bash_call 'ls && grep -R foo .')"
  check deny "$h" "$(bash_call 'find . -name "*.ts"')"
  check deny "$h" "$(bash_call 'rtk find . -name "*.ts"')"
  check pass "$h" "$(bash_call 'grep -n "getRest" -A40 src/client.ts | head')"
  check pass "$h" "$(bash_call 'ps aux | grep -r node')"
  check pass "$h" "$(bash_call "docker compose exec -T app sh -c 'grep -rn x vendor; find . -name y'")"
  check pass "$h" "$(bash_call 'git commit -m "use grep -r here; find . -name x"')"
done

for h in prefer-python3.sh bash-guards.sh; do
  check deny "$h" "$(bash_call 'python script.py')"
  check deny "$h" "$(bash_call 'rtk python -m json.tool a.json')"
  check pass "$h" "$(bash_call 'python3 script.py')"
  check pass "$h" "$(bash_call 'git commit -m "fix python runner"')"
done

loop='until rg -q "^done$" e2e.log; do sleep 10; done; tail -n 30 e2e.log'
for h in no-poll-loops.sh bash-guards.sh; do
  check deny "$h" "$(bash_call "$loop")"
  check pass "$h" "$(jq -n --arg c "$loop" '{tool_name: "Bash", tool_input: {command: $c, run_in_background: true}}')"
  check pass "$h" "$(jq -n --arg c "$loop" '{tool_name: "Monitor", tool_input: {command: $c, description: "e2e", timeout_ms: 60000}}')"
  check pass "$h" "$(bash_call 'sleep 1; echo done')"
done

# Denials must win over ask prompts when both appear in one command.
check ask bash-guards.sh "$(bash_call 'rm -rf ~/something')"
check deny bash-guards.sh "$(bash_call 'grep -rn foo src && rm -rf ~/something')"
check pass bash-guards.sh "$(bash_call 'rtk git status')"

# 3. Print the result.
echo "--------- Result ---------"
if [[ $failures -gt 0 ]]; then
  echo "$failures failed"
  exit 1
fi
echo "all passed"
