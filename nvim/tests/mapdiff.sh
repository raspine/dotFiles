#!/usr/bin/env bash
# Report mappings defined in Vim (with the real vimrc) that are missing in
# Neovim. Prints "mode lhs" lines for every missing mapping that is not in
# mapdiff-allow.txt and exits 1 if there are any.
set -u
here="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# Each editor writes "mode<TAB>lhs" lines. Vim: global mappings (coc's are
# global). Neovim: global + buffer-local in a Lua buffer with lua_ls attached,
# because native LSP mappings are buffer-local (set on LspAttach).
dump='for m in ["n","x","o","i","c"] | for d in maplist() | if d.mode =~# m || (d.mode ==# " " && m =~# "[nxo]") || (d.mode ==# "v" && m ==# "x") || (d.mode ==# "!" && m =~# "[ic]") | if (g:with_buffer || d.buffer == 0) && d.lhs !~# "^<Plug>" && d.lhs !~# "^<SNR>" | call add(g:out, m .. "\t" .. d.lhs) | endif | endif | endfor | endfor'

vim -N -u ~/.vim/vimrc -i NONE -es \
  -c 'let g:out = [] | let g:with_buffer = 0' -c "$dump" -c "call writefile(uniq(sort(g:out)), '$tmp/vim')" -c 'qa!' </dev/null
nvim --headless -c "edit $here/fixtures/sample.lua" \
  -c 'lua vim.wait(30000, function() return #vim.lsp.get_clients({ bufnr = 0 }) > 0 end, 200)' \
  -c 'lua vim.wait(15000, function() vim.api.nvim_exec_autocmds("InsertEnter", { buffer = 0 }); return vim.fn.maparg("<CR>", "i") ~= "" end, 200)' \
  -c 'let g:out = [] | let g:with_buffer = 1' -c "$dump" -c "call writefile(uniq(sort(g:out)), '$tmp/nvim')" -c 'qa!' 2>/dev/null

# Normalise leader so "\ev" and "<Bslash>ev" compare equal.
sed -i 's/<Bslash>/\\/g; s/<Leader>/\\/g' "$tmp/vim" "$tmp/nvim"
for f in "$tmp/vim" "$tmp/nvim"; do LC_ALL=C sort -u -o "$f" "$f"; done

grep -v '^\s*#' "$here/mapdiff-allow.txt" | sed 's/\s*#.*$//' | grep -v '^\s*$' | LC_ALL=C sort -u > "$tmp/allow"
LC_ALL=C comm -23 "$tmp/vim" "$tmp/nvim" | LC_ALL=C comm -23 - "$tmp/allow" > "$tmp/missing"

if [ -s "$tmp/missing" ]; then
  echo "Mappings in Vim but missing in Neovim:"
  cat "$tmp/missing"
  exit 1
fi
echo "mapdiff: no missing mappings ($(wc -l < "$tmp/vim") vim mappings checked)"
