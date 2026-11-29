#!/usr/bin/env bash
# Run only in a disposable checkout. The output directory must be outside it.
# A temporary index captures new and deleted files without modifying the real index.
set -euo pipefail
out=$1
mkdir -p "$out"
git rev-parse HEAD > "$out/checkout-sha.txt"
regen_status=0
python3 scripts/regen.py > "$out/regen.log" 2>&1 || regen_status=$?
printf '%s\n' "$regen_status" > "$out/regen-exit-code.txt"
index=$(mktemp "$out/index.XXXXXX")
rm "$index"
trap 'rm -f "$index" "$index.lock"' EXIT
export GIT_INDEX_FILE="$index"
git read-tree HEAD
git add -A -- .
git diff --cached --binary --no-ext-diff --no-textconv HEAD -- > "$out/regeneration.patch"
git diff --cached --name-status HEAD -- > "$out/changed-paths.txt"
cat "$out/regen.log"
if [[ "$regen_status" != 0 || -s "$out/regeneration.patch" ]]; then
  cat "$out/changed-paths.txt"
  exit 1
fi
