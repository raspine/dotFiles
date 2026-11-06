#!/usr/bin/env bash
# Run headless Neovim tests. Usage: run.sh [test_file...]
# With no arguments runs every tests/test_*.lua, each in its own nvim.
set -u
here="$(cd "$(dirname "$0")" && pwd)"
if [ $# -eq 0 ]; then
  set -- "$here"/test_*.lua
fi
files=0
failed=0
for f in "$@"; do
  files=$((files + 1))
  f="$(cd "$(dirname "$f")" && pwd)/$(basename "$f")"
  echo "== $(basename "$f")"
  if ! timeout 180 nvim --headless -c "luafile $f" 2>&1; then
    failed=$((failed + 1))
    echo "-- $(basename "$f") FAILED"
  fi
  echo
done
echo "$files files, $failed failed"
[ "$failed" -eq 0 ]
