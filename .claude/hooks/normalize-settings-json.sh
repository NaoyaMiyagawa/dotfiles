#!/usr/bin/env bash
# SessionStart hook: keep ~/.claude/settings.json from showing up as modified
# in git when only its formatting changed.
#
# Other writers reformat this file (Adrafinil rewrites it with `"key" : value`
# spacing when it reinstalls its hooks; Claude Code uses insertion order). The
# `jsonsort` clean filter in .gitattributes already makes those rewrites
# invisible to `git diff` and commits, but `git status` still reports ` M`
# because git skips the filter when the on-disk size differs from the cached
# stat, and raw-file diff viewers show every reformatted line.
#
# Flow:
#   1. Rewrite the file as `jq -S` output (sorted keys, 2-space indent), atomically
#      and only when the bytes differ. Arrays and `_adrafinil` tags are kept:
#      hook order matters and Adrafinil finds its own hooks by that tag.
#   2. If the filtered content equals the index, re-add the file so git
#      refreshes its cached stat. Real edits are never staged.
#
# Exit 0 always: a formatting helper must never block a session.
# Override the target with SETTINGS_FILE (used by the test).

set -u

file=$(realpath "${SETTINGS_FILE:-$HOME/.claude/settings.json}" 2>/dev/null) || exit 0
command -v jq >/dev/null 2>&1 || exit 0

# 1. Canonicalize on disk.
tmp="$file.normalize.$$"
if jq -S . "$file" >"$tmp" 2>/dev/null && [[ -s "$tmp" ]] && ! cmp -s "$tmp" "$file"; then
  mv -f "$tmp" "$file"
else
  rm -f "$tmp"
fi

# 2. Refresh git's stat cache when nothing real changed.
dir=$(dirname "$file")
if git -C "$dir" rev-parse --is-inside-work-tree >/dev/null 2>&1 \
  && git -C "$dir" ls-files --error-unmatch -- "$file" >/dev/null 2>&1 \
  && git -C "$dir" diff --quiet -- "$file" 2>/dev/null; then
  git -C "$dir" add -- "$file" 2>/dev/null
fi

exit 0
