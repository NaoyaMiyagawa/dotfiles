#!/bin/zsh
# Extract the last 24h of user feedback across Claude, Codex, and Antigravity transcripts.
#
# Usage: mine.sh <out-dir> [current-session-id]
#
# Steps:
#   1. Shortlist recent (<24h) user session JSONL transcripts from Claude Code,
#      Codex (excluding `codex exec`, subagent, and guardian runs), and Antigravity.
#   2. Extract user text turns into `<out-dir>/turns.jsonl` (tagged `[provider:id]`).
#   3. Extract difit review tool outputs into `<out-dir>/difit.txt`.
#   4. Print line counts for verification.
#
# Exit 0 proves `files.txt`, `turns.jsonl`, and `difit.txt` were written cleanly.

set -euo pipefail

out=$1
self=${2:-__none__}
here=${0:A:h}
mkdir -p "$out"
: > "$out/files.txt"
: > "$out/turns.jsonl"
: > "$out/difit.txt"

# Return 0 when a Codex rollout JSONL belongs to a direct user session (not codex exec, subagents, or guardian).
is_user_codex_session() {
  head -n 1 "$1" 2>/dev/null | jq -e '
    .type == "session_meta"
    and .payload.originator != "codex_exec"
    and .payload.thread_source == "user"
    and (.payload.source | type == "string")
  ' >/dev/null 2>&1
}

# 1. Shortlist recent transcripts across Claude, Codex, and Antigravity.
if [[ -d ~/.claude/projects ]]; then
  fd -H --no-ignore -e jsonl --changed-within 24h . ~/.claude/projects \
    | grep -v -e "$self" -e /subagents/ >> "$out/files.txt" || true
fi

if [[ -d ~/.codex/sessions ]]; then
  while IFS= read -r f; do
    [[ -n "$f" ]] && is_user_codex_session "$f" && print -r -- "$f" >> "$out/files.txt"
  done < <(fd -H --no-ignore -e jsonl --changed-within 24h . ~/.codex/sessions | grep -v -e "$self" || true)
fi

for agy_root in ~/.t3/userdata/providers/antigravity ~/.gemini/antigravity/brain; do
  [[ -d "$agy_root" ]] || continue
  fd -H --no-ignore -g 'transcript_full.jsonl' --changed-within 24h "$agy_root" \
    | grep -v -e "$self" >> "$out/files.txt" || true
done

# 2-3. Extract user turns and difit review blocks in single jq passes.
if [[ -s "$out/files.txt" ]]; then
  xargs jq -c -f "$here/user-turns.jq" < "$out/files.txt" > "$out/turns.jsonl"
  xargs jq -rc -f "$here/difit-comments.jq" < "$out/files.txt" > "$out/difit.txt"
fi

# 4. Print summary counts.
print -- "--------- Result ---------"
wc -l "$out/files.txt" "$out/turns.jsonl" "$out/difit.txt"
