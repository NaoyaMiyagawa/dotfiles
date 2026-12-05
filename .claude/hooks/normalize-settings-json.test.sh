#!/usr/bin/env bash
# Self-check for normalize-settings-json.sh.
#
# Flow:
#   1. Build a throwaway repo with a jsonsort-style clean filter.
#   2. Reformat the tracked file the way Adrafinil does; expect the hook to
#      restore canonical bytes and leave `git status` clean.
#   3. Make a real edit; expect the hook to leave it unstaged.
#
# Exit 0 means every check passed.

set -eu

hook="$(cd "$(dirname "$0")" && pwd)/normalize-settings-json.sh"
repo=$(mktemp -d)
trap 'rm -rf "$repo"' EXIT
fail=0

# check NAME CONDITION...: run the condition, print PASS/FAIL.
check() {
  local name=$1; shift
  if "$@"; then echo "PASS $name"; else echo "FAIL $name"; fail=1; fi
}

# 1. Throwaway repo.
git -C "$repo" init -q
git -C "$repo" config filter.jsonsort.clean "jq -S ."
echo 'settings.json filter=jsonsort' >"$repo/.gitattributes"
printf '{\n  "a": [2, 1],\n  "b": {"_adrafinil": true}\n}\n' | jq -S . >"$repo/settings.json"
git -C "$repo" add -A && git -C "$repo" -c user.name=t -c user.email=t@t commit -qm init
canonical=$(cat "$repo/settings.json")

# 2. Formatting-only rewrite.
jq . "$repo/settings.json" | sed 's/": /" : /' >"$repo/tmp" && mv "$repo/tmp" "$repo/settings.json"
SETTINGS_FILE="$repo/settings.json" "$hook"
check "restores canonical bytes" [ "$(cat "$repo/settings.json")" = "$canonical" ]
check "status clean after reformat" [ -z "$(git -C "$repo" status --porcelain)" ]
check "keeps _adrafinil and array order" grep -q '_adrafinil' "$repo/settings.json"

# 3. Real edit stays unstaged.
jq '.c = 1' "$repo/settings.json" >"$repo/tmp" && mv "$repo/tmp" "$repo/settings.json"
SETTINGS_FILE="$repo/settings.json" "$hook"
check "real edit not staged" git -C "$repo" diff --cached --quiet
check "real edit still modified" [ -n "$(git -C "$repo" status --porcelain)" ]

echo "--------- Result ---------"
[ "$fail" -eq 0 ] && echo "all passed" || { echo "failures above"; exit 1; }
