# Neovim migration — design

Date: 2026-11-06
Branch: `nvim`

## Goal

Run Neovim (terminal only) as the daily editor, using Neovim's built-in LSP
and treesitter instead of coc.nvim, while keeping the existing workflow
(mappings, F-key build/run/debug, own `raspine/*` plugins) intact.

## Constraints

- gvim + `.vimrc` must keep working, unchanged, on both machines (home and
  work share this repo). The two editors live side by side until gvim is
  retired; switching is per machine.
- Language settings live in one place (`ftplugin/*.vim`), shared by both
  editors. No duplicated per-language config.
- Terminal Neovim only (incl. tmux). No GUI config.
- Plugin versions are identical on both machines (committed lockfile).

## Success criteria

- `nvim` starts with no errors on a fresh `install.sh` run.
- Every non-coc mapping from `.vimrc` exists in Neovim on the same key; every
  coc mapping exists on the same key backed by native LSP (exceptions listed
  below).
- LSP attaches for C/C++, JS/TS, Python, Lua, Bash, CMake and JSON.
- gvim shows no new errors after the shared ftplugin changes.

## Layout

```
dotFiles/
├── .vimrc, ftplugin/*.vim        unchanged except the guards/fixes below
└── nvim/                          symlinked to ~/.config/nvim
    ├── init.lua                   mapleader = "\", loads config modules then lazy.nvim
    ├── lazy-lock.json             committed
    ├── lua/config/
    │   ├── options.lua
    │   ├── keymaps.lua
    │   ├── autocmds.lua
    │   └── functions.lua
    ├── lua/plugins/
    │   ├── editing.lua            tpope plugins, CamelCaseMotion, visual-star-search,
    │   │                          table-mode, QFEnter, vim-suda
    │   ├── tools.lua              asyncrun, vim-test, fzf.vim (+ Files/Rg/Ra/Colors cmds, Q* maps)
    │   ├── mine.lua               raspine/vim-{target,testdog,breakgutter,git-project,
    │   │                          code-runner,xc,smart-idf-button,fswitch}
    │   ├── ui.lua                 lualine, vim-hybrid-material, vim-colors-solarized
    │   ├── treesitter.lua         nvim-treesitter (main), nvim-treesitter-textobjects
    │   ├── lsp.lua                nvim-lspconfig, mason.nvim, mason-lspconfig
    │   ├── completion.lua         blink.cmp
    │   └── copilot.lua            copilot.lua, CopilotChat.nvim (+ plenary.nvim)
    ├── after/ftplugin/*.vim       relative symlinks → ../../../ftplugin/*.vim (in git)
    └── tests/                     headless smoke tests (see Testing)
```

Plugin manager: **lazy.nvim** (bootstrapped from `init.lua`). Plugin data,
undo and swap go to Neovim's own `~/.local/{share,state}/nvim`, separate from
Vim's.

### install.sh

- Add `neovim` and `tree-sitter-cli` to the pacman package list.
- `clever_ln_s ~/dotFiles/nvim ~/.config/nvim`.
- Fix existing bug: line linking `~/dotFiles/after/ftplugin/c.vim` →
  `~/dotFiles/ftplugin/c.vim`.

## Options (`options.lua`)

Port of `.vimrc` "general", "wild mode", "searching", "line wrapping" and
coc-related options: `noswapfile`, `modeline`/`modelines=5`, `showmode`,
`showcmd`, `hidden`, `showmatch`, `cursorline`, `number`+`relativenumber`,
`undofile`, `splitright`, `formatoptions=qrn1`, `nofixendofline`, no bells,
`nojoinspaces`, `tags+=.tags`, `mouse=a`, `wildmode=list:longest`,
`nowildignorecase`, `nofileignorecase`, `ignorecase`, `smartcase`, `hlsearch`,
`nowrap`, `textwidth=79`, `colorcolumn=85`, `nobackup`, `nowritebackup`,
`cmdheight=2`, `updatetime=300`, `shortmess+=c`, `signcolumn=yes`,
`listchars=eol:¬,tab:>·,trail:~,extends:>,precedes:<,space:.`,
`termguicolors`.

Dropped (Neovim default or not applicable): `vim-sensible`, `nocompatible`,
`ttyfast`, `encoding`, `t_SI/t_SR/t_EI`, `guioptions`, `guifont`,
`printfont`, `printoptions`.

## Keymaps (`keymaps.lua`)

All non-plugin mappings from `.vimrc` ported 1:1 with `vim.keymap.set`, same
keys and modes: `<c-z>`/`Q` disabled, `/` → `/\v` (n, x), `<C-F>` (insert
uppercase word), `<F11>` list toggle, Stamp `S` / `gS`, CamelCaseMotion
`x`/`X`/`ix`/`iX`/`<C-l>`/`<C-h>`, clipboard `<C-c>`/`<C-x>`/`<C-v>`,
`<c-w>[`, all `<leader>` groups (`h j l x t r v w e c p b g z s n`, `q`),
`<C-s>` SmartSave, `<space>` window prefix, `<space>9`, `<space>n`, `<F6>`
AsyncStop, fzf `Q:` `Q/` `QF` `QG` `QC` `QL` `QB` `QT` `QK`, `<leader>rg`.

Exceptions:
- `:w!!` (sudo tee) → cabbrev to `:SudaWrite` (vim-suda); sudo cannot prompt
  inside Neovim.
- `map Y y$` dropped (Neovim default).
- New: `<leader>en` opens `~/dotFiles/nvim/init.lua`.

Clipboard maps need a clipboard provider: `xclip` (X11 session; present on
this machine). Add `xclip` to the pacman list in `install.sh` so the other
machine has it too.

## Autocommands (`autocmds.lua`)

- `VimEnter` → `cd ~/work`.
- `*.tid` → markdown, `*.js.tid` → javascript, `*.ino` → c.
- `DirChanged` (global scope) → `InitWorkspace()`. Replaces `cd-hook`'s
  `User chdir`.
- `QuickFixCmdPost *` → `asyncrun#quickfix_toggle(8, 1)`.
- `FileType fugitive` → buffer-local `q` closes and returns to previous window.
- Hex editing of `*.bin` via `xxd` (same behaviour as `.vimrc` `Binary` group).
- `CursorHold`/`CursorMoved` → LSP document highlight / clear, when the
  attached client supports it.

## Functions (`functions.lua`)

Lua ports, exposed as commands/mapped the same way as today:
`InitWorkspace` (uses `vim.fn.GP_is_repo`, `GP_get_vim_dirs`,
`GP_get_root_name`, `GP_get_files`, `ObsessionStatus`, `FugitiveDetect`),
`SmartSave`, `DeleteHiddenBuffers`, `DeleteBranch` (+ `:DeleteBranch`),
`:WipeReg`. `HardCopy` dropped (no `:hardcopy` in Neovim).

## LSP (`lsp.lua`)

- Neovim 0.12 `vim.lsp.config` / `vim.lsp.enable`; server defaults from
  nvim-lspconfig.
- mason.nvim + mason-lspconfig install and enable: `ts_ls`, `eslint`,
  `basedpyright`, `lua_ls`, `bashls`, `neocmakelsp`, `jsonls`.
- `clangd` from the system (pacman), enabled directly, not via mason.
  Replaces ccls; uses `compile_commands.json` as created by `:CMake`.
- Diagnostics: signs + virtual text.
- Neovim's default `gr*` maps (`grn`, `grr`, `gra`, `gri`, `grt`) and `gO`
  are deleted so `gr` does not wait on `timeoutlen`.
- eslint: fix-all on `BufWritePre` for javascript/typescript buffers
  (replaces `eslint.autoFixOnSave`).

Buffer-local maps on `LspAttach`:

| Key | Mode | Action |
|---|---|---|
| `[g` / `]g` | n | `vim.diagnostic.jump({count=-1/1})` |
| `gd` | n | definition |
| `gy` | n | implementation |
| `gr` | n | references |
| `K` | n | hover (non-LSP buffers keep `keywordprg`) |
| `<leader>rn` | n | rename |
| `<leader>f` | n, x | format (range in visual); `cpp.vim` still overrides with `:MyClangFormat` |
| `<leader>a` | n, x | code action |
| `<leader>ac` | n | code action for current line |
| `<leader>qf` | n | code action filtered to `quickfix`, auto-apply if single |
| `<leader>o` | n | document symbols → location list |
| `<leader>O` | n | workspace symbols (prompt) → quickfix |
| `<Tab>` | n, x | LSP selection range, **only if** Neovim 0.12 exposes it; otherwise not mapped |

Commands: `:Format` (LSP format), `:OR` (organize-imports code action),
`:Prettier` (`!npx prettier --write %` then `:e`).

## Completion (`completion.lua`)

blink.cmp, sources: LSP, path, buffer, snippets (built-in `vim.snippet`).
Signature help enabled.

Keys (insert mode):
- `<Tab>`: accept Copilot suggestion if visible → else next menu item if menu
  open → else literal tab.
- `<S-Tab>`: previous item. `<C-Space>`: show menu. `<CR>`: accept selected
  item, otherwise newline.

Disabled in `markdown` and the CopilotChat buffer (as `b:coc_suggest_disable`
today).

## Treesitter (`treesitter.lua`)

nvim-treesitter (main branch; requires `tree-sitter-cli`). Parsers: c, cpp,
python, javascript, typescript, tsx, json, lua, bash, cmake, html, css, hcl,
make, markdown, markdown_inline, vim, vimdoc, gitcommit, diff. Highlighting
started on `FileType` for those languages via `vim.treesitter.start()`.

nvim-treesitter-textobjects: `if` / `af` (function inner/outer) in x and o
modes.

Removed: vim-javascript, typescript-vim, vim-hcl, vim-systemd-syntax
(Neovim runtime has systemd syntax). Kept: vim-openscad, vim-xc (no parsers).

## UI (`ui.lua`)

lualine:
- Tabline: `buffers` component, filename only.
- a: `branch`, truncated to 20 chars.
- b: `CMakeStat()` if `exists('*CMakeStat')`, else empty.
- c: filename. x: encoding/fileformat, shown only when not `utf-8`/`unix`;
  filetype.
- z: `ObsessionStatus('$','')`, `progress`, `location`.
- Theme `auto`.

Colorscheme `hybrid_material`, `background=dark`. `<leader>ns` /
`<leader>nm` switch to solarized-light / hybrid_material-dark.

tmux: `.tmux.conf` currently has no truecolor setting; add
`set -as terminal-features ",*:RGB"` so `termguicolors` renders correctly
inside tmux.

## Copilot (`copilot.lua`)

- copilot.lua: inline suggestions, `auto_trigger = true`, built-in keymaps
  disabled (accept handled by blink `<Tab>`), panel disabled. Auth shared via
  `~/.config/github-copilot`.
- CopilotChat.nvim (depends on plenary.nvim): `<leader>cp` →
  `:CopilotChatOpen`.

## Shared ftplugin changes

| File | Change | Affects gvim |
|---|---|---|
| `cpp.vim` | wrap `airline#parts#define` / `airline_section_*` in `if !has('nvim')` | no |
| `cpp.vim`, `c.vim` | `if has('nvim')`: `foldmethod=expr`, `foldexpr=v:lua.vim.treesitter.foldexpr()` instead of `syntax` | no |
| `javascript.vim`, `typescript.vim` | wrap coc `:Prettier` definition in `if !has('nvim')` | no |
| `c, cmake, html, json, lua, sh, javascript, typescript, vim` | global `set` → `setlocal` (stops settings leaking to other buffers) | yes (bug fix) |
| `cpp.vim` | `lt s:file_path` → `let s:file_path` in `s:cpp_format` | yes (bug fix) |
| `xc.vim` | untouched (has an uncommitted machine-local change) | — |

Out of scope: `python.vim` sets `test#strategy = "dispatch"` without
vim-dispatch installed — existing, left as is.

## Testing

1. Headless install: `nvim --headless "+Lazy! sync" +qa`, then parser
   install; both exit 0 with no errors.
2. `nvim/tests/smoke.lua`, run with `nvim --headless -l`: for sample files of
   type c, cpp, javascript, typescript, python, lua, sh, cmake, json, xc —
   open, assert `v:errmsg` empty, expected ftplugin option values set,
   treesitter active where a parser exists, and (with a wait) an LSP client
   attached for LSP languages.
3. Mapping diff: dump normal/visual/insert mapping LHS from `vim` and `nvim`,
   diff; every difference must be one of the documented exceptions.
4. gvim regression: `vim` headless opening the same sample files, assert no
   errors.
5. Manual checklist (user): `F5` in a CMake project, CMake segment in lualine,
   Copilot accept via `<Tab>`, `<leader>cp`, `InitWorkspace` on `:cd`,
   `:w!!`.

## Rollout

All work on branch `nvim`. Nothing reaches either machine until merged to
`master` and `install.sh` is run there. gvim is unaffected until then, and
after (apart from the two listed bug fixes).
