#!/usr/bin/env bash
# gvim regression: open every fixture in Vim with the real vimrc (~/.vim/vimrc, linked by install.sh) and fail on
# any error message. Guards the shared ftplugin/ files against nvim-only edits.
set -u
fixtures="$(cd "$(dirname "$0")/fixtures" && pwd)"
rc=0
for f in "$fixtures"/*; do
  out=$(timeout 60 vim -N -u ~/.vim/vimrc -i NONE -es \
    -c 'set nomore' \
    -c "edit $f" \
    -c 'if v:errmsg != "" | echo v:errmsg | cquit 1 | endif' \
    -c 'qa!' </dev/null 2>&1)
  if [ $? -ne 0 ]; then
    echo "FAIL $(basename "$f"): $out"
    rc=1
  else
    echo "PASS $(basename "$f")"
  fi
done
exit $rc
