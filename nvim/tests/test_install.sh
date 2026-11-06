#!/usr/bin/env bash
# Tests for install.sh: package step is actually called, clever_ln_s handles
# broken links and existing directories.
set -u
repo="$(cd "$(dirname "$0")/../.." && pwd)"
eval "$(sed -n '/^clever_ln_s()/,/^}/p' "$repo/install.sh")"
t="$(mktemp -d)"; trap 'rm -rf "$t"' EXIT
rc=0
check() { if eval "$2"; then echo "PASS $1"; else echo "FAIL $1"; rc=1; fi; }

check 'answering y runs install_packages' \
  "grep -qE '^\s*\[yY\] \) install_packages;' '$repo/install.sh'"

mkdir "$t/src"; echo x > "$t/src/f"
ln -s "$t/missing" "$t/broken"
clever_ln_s "$t/src/f" "$t/broken"
check 'broken symlink is repointed' "[ \"\$(readlink '$t/broken')\" = '$t/src/f' ]"

ln -s "$t/src/f" "$t/good"
clever_ln_s "$t/other" "$t/good"
check 'working symlink is left alone' "[ \"\$(readlink '$t/good')\" = '$t/src/f' ]"

echo old > "$t/file"
clever_ln_s "$t/src/f" "$t/file"
check 'regular file backed up and linked' "[ -L '$t/file' ] && [ \"\$(cat '$t/file_bak')\" = old ]"

mkdir "$t/dir"; echo keep > "$t/dir/k"
clever_ln_s "$t/src" "$t/dir"
check 'existing directory backed up and linked' "[ -L '$t/dir' ] && [ \"\$(readlink '$t/dir')\" = '$t/src' ] && [ -f '$t/dir_bak/k' ] && [ ! -e '$t/src/src' ]"
exit $rc
