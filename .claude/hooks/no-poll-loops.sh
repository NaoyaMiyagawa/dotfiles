#!/usr/bin/env bash
# PreToolUse hook on Bash: block foreground busy-wait polling loops.
#
# The model sometimes "waits" for background work (Codex runs, CI, servers) by
# spinning in `until/while ...; do sleep N; done` inside a single Bash call.
# That blocks the whole turn with zero output until the Bash timeout kills it,
# which looks like a hang — deny the loop and say what to do instead.
#
# The same loop with run_in_background, or inside the Monitor tool, does not
# block the turn: the harness re-invokes the model when it exits. That is the
# only way to wait on a condition no command reports, such as another
# session's Playwright run ending, so it is let through. Denying it cost 49
# round trips in November 2026.
#
# Composes with prefer-rg-fd.sh / rtk-rewrite.sh: each hook gets its own stdin
# copy, denials win.

input=$(cat)
[[ $input != *sleep* ]] && exit 0

if ! command -v jq >/dev/null 2>&1; then
  exit 0
fi

cmd=$(jq -r '.tool_input.command // empty' <<<"$input")
[ -z "$cmd" ] && exit 0

# Monitor calls reach this hook too; they carry timeout_ms, which Bash calls never do.
non_blocking=$(jq -r '.tool_input.run_in_background == true or .tool_name == "Monitor" or (.tool_input | has("timeout_ms"))' <<<"$input")
[[ $non_blocking == true ]] && exit 0

# Flatten to one line so the regex sees multi-line loops too.
flat=$(printf '%s' "$cmd" | tr '\n' ' ')

# A shell loop (while/until/for ... do ... done) whose body runs sleep.
if printf '%s' "$flat" | grep -qE '\b(while|until|for)\b.*[;&[:space:]]do\b.*\bsleep\b.*\bdone\b'; then
  jq -n --arg reason "Busy-wait polling loops are not allowed: they block the turn with no output until the Bash timeout kills them. Instead: (1) launch the long-running command with run_in_background: true and END YOUR TURN — the harness re-invokes you when it completes; to wait on a condition, rerun this same loop with run_in_background: true; (2) to check progress once, use a single bounded read like \`tail -n 50 <file>\` with no loop; (3) if you are intentionally writing a script file that contains a loop, create it with the Write tool, not a Bash heredoc." '{
    hookSpecificOutput: {
      hookEventName: "PreToolUse",
      permissionDecision: "deny",
      permissionDecisionReason: $reason
    }
  }'
  exit 0
fi

exit 0
