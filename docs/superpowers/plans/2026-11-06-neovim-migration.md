# Neovim Migration Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A terminal Neovim config in `dotFiles/nvim/` that reproduces the gvim workflow from `.vimrc` on native LSP + treesitter, sharing `ftplugin/*.vim` with gvim.

**Architecture:** `nvim/` is symlinked to `~/.config/nvim`. `init.lua` loads `lua/config/*` (options, keymaps, autocmds, functions) and lazy.nvim, which imports one spec file per plugin group from `lua/plugins/`. Language settings stay in the shared `ftplugin/*.vim`, reached via relative symlinks in `nvim/after/ftplugin/`, with `has('nvim')` guards for Vim-only parts.

**Tech Stack:** Neovim 0.12.6, Lua, lazy.nvim, nvim-lspconfig, mason.nvim, mason-lspconfig, nvim-treesitter (main), nvim-treesitter-textobjects (main), blink.cmp, lualine.nvim, copilot.lua, CopilotChat.nvim, vim-suda; existing Vimscript plugins.

**Spec:** `docs/superpowers/specs/2026-11-06-neovim-migration-design.md`

## Global Constraints

- Branch `nvim`; never commit `ftplugin/xc.vim` (it carries an uncommitted machine-local change).
- `.vimrc` is not modified. gvim behaviour changes only by the two bug fixes in Task 4.
- Terminal Neovim only; no GUI options.
- `mapleader = "\\"` (backslash), set before any mapping or plugin loads.
- `lazy-lock.json` is committed after every task that adds plugins.
- clangd comes from the system (`/usr/bin/clangd`), never from mason.
- Mason servers: `ts_ls`, `eslint`, `basedpyright`, `lua_ls`, `bashls`, `neocmakelsp`, `jsonls`.
- Every commit message ends with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Tests need network on first run (lazy/mason/parser installs).

## Review Focus

1. `:cd` into a directory that is not a git repo — `DirChanged` → `InitWorkspace` must warn, not throw an error (cd-hook fires on every cd today). Test in Task 5.
2. Opening a C++ file in Neovim where airline does not exist — `cpp.vim` must load without error and `CMakeStat()` must still be defined. Test in Task 4.
3. Writing a `*.bin` file opened in hex mode — bytes on disk must be identical after `:w`. Test in Task 5.
4. `<Tab>` in insert mode with no completion menu and no Copilot suggestion — must insert a literal tab (spaces with `expandtab`). Test in Task 9.
5. Starting Neovim on a machine without `~/work` — startup must not error. Test in Task 5.

---

## File map

| Path | Responsibility | Task |
|---|---|---|
| `nvim/init.lua` | leader, require config modules, bootstrap lazy | 1 |
| `nvim/lua/config/options.lua` | options | 2 |
| `nvim/lua/plugins/{editing,tools,mine,ui}.lua` | Vimscript plugins, colorscheme, lualine | 3, 10 |
| `nvim/after/ftplugin/*.vim` | symlinks to shared ftplugins | 4 |
| `ftplugin/*.vim` | guards + setlocal fixes | 4 |
| `nvim/lua/config/{keymaps,functions,autocmds}.lua` | mappings, ported functions, autocmds | 5, 6 |
| `nvim/lua/plugins/treesitter.lua` | parsers, highlight, textobjects | 7 |
| `nvim/lua/plugins/lsp.lua` | servers, diagnostics, LspAttach maps, commands | 8 |
| `nvim/lua/plugins/{completion,copilot}.lua` | blink, copilot, chat | 9 |
| `nvim/tests/*` | harness, fixtures, tests | all |
| `install.sh`, `.tmux.conf` | install + truecolor | 11 |

---

### Task 1: Scaffold, lazy bootstrap, test harness

**Files:**
- Create: `nvim/init.lua`, `nvim/lua/config/{options,keymaps,autocmds,functions}.lua` (empty modules returning `{}` / no-ops), `nvim/lua/plugins/editing.lua` (returns `{}` for now — lazy needs one spec file)
- Create: `nvim/tests/helpers.lua`, `nvim/tests/run.sh`, `nvim/tests/test_startup.lua`
- Create: `nvim/tests/fixtures/` with `sample.c`, `sample.cpp`, `sample.ts`, `sample.js`, `sample.py`, `sample.lua`, `sample.sh`, `sample.json`, `sample.xc`, `CMakeLists.txt`, `sample.md` — each a few lines of valid code containing at least one function (needed for folds/textobjects/LSP).

**Interfaces:**
- Produces `tests/helpers.lua` returning `T` with `T.test(name: string, fn: function)`, `T.eq(actual, expected, msg?)`, `T.ok(cond, msg?)`, `T.fixture(name: string) -> string` (absolute path), `T.done()` (prints `PASS/FAIL name: msg` per test, then `qa!` on success or `cquit <failcount>`). A test that throws counts as FAIL with the error text.
- Produces `tests/run.sh [test_file...]`: with no args runs every `tests/test_*.lua`; each file in its own `timeout 180 nvim --headless -c "luafile <file>"`; exits non-zero if any file fails; prints a summary line `N files, M failed`.
- Produces `init.lua` order: `vim.g.mapleader = "\\"`, `vim.g.maplocalleader = "\\"`, require `config.options`, `config.functions`, `config.keymaps`, `config.autocmds`, then lazy bootstrap (clone `folke/lazy.nvim` stable into `stdpath('data')/lazy/lazy.nvim` if missing) and `require('lazy').setup({ spec = { { import = 'plugins' } }, change_detection = { enabled = false }, install = { colorscheme = { 'habamax' } } })`.

- [ ] **Step 1: Link the config dir**
Run: `ln -s ~/dotFiles/nvim ~/.config/nvim` (target does not exist today). Expected: `readlink ~/.config/nvim` prints `/home/jsc/dotFiles/nvim`.

- [ ] **Step 2: Write `tests/helpers.lua`, `tests/run.sh`, fixtures and the failing test `test_startup.lua`**
```lua
local T = dofile(vim.fn.expand('<sfile>:p:h') .. '/helpers.lua')
T.test('leader is backslash', function() T.eq(vim.g.mapleader, '\\') end)
T.test('lazy is loaded', function() T.ok(package.loaded['lazy'] ~= nil) end)
T.test('no startup error', function() T.eq(vim.v.errmsg, '') end)
T.done()
```

- [ ] **Step 3: Run it to verify it fails**
Run: `nvim/tests/run.sh nvim/tests/test_startup.lua` — Expected: FAIL (no `init.lua` yet: leader is nil).

- [ ] **Step 4: Write `init.lua` and the empty modules per Interfaces**

- [ ] **Step 5: Run to verify it passes**
Run: `nvim/tests/run.sh nvim/tests/test_startup.lua` — Expected: `1 files, 0 failed`.

- [ ] **Step 6: Commit** `nvim/` (incl. `lazy-lock.json`) — `feat(nvim): scaffold config, lazy bootstrap, test harness`

---

### Task 2: Options

**Files:** Modify `nvim/lua/config/options.lua`; Test `nvim/tests/test_options.lua`

- [ ] **Step 1: Write failing test** — one `T.eq` per option, values from spec "Options": `swapfile=false`, `modeline=true`, `modelines=5`, `showmode`, `showcmd`, `hidden`, `showmatch`, `cursorline`, `number`, `relativenumber`, `undofile`, `splitright`, `formatoptions='qrn1'`, `fixendofline=false`, `errorbells=false`, `visualbell=true`, `joinspaces=false`, `tags` contains `.tags`, `mouse='a'`, `wildmode='list:longest'`, `wildignorecase=false`, `fileignorecase=false`, `ignorecase`, `smartcase`, `hlsearch`, `wrap=false`, `textwidth=79`, `colorcolumn='85'`, `backup=false`, `writebackup=false`, `cmdheight=2`, `updatetime=300`, `shortmess` contains `c`, `signcolumn='yes'`, `listchars` == `eol:¬,tab:>·,trail:~,extends:>,precedes:<,space:.`, `termguicolors=true`. Check global values (`vim.go`/`vim.o`), since no buffer ftplugin is involved.
- [ ] **Step 2: Run** `run.sh nvim/tests/test_options.lua` — Expected: FAIL on several options.
- [ ] **Step 3: Implement** with `vim.opt`. Nothing from the spec's "Dropped" list.
- [ ] **Step 4: Run** — Expected: pass; also re-run `test_startup.lua`.
- [ ] **Step 5: Commit** — `feat(nvim): port options`

---

### Task 3: Vimscript plugins and colorscheme

**Files:** Create `nvim/lua/plugins/{editing,tools,mine,ui}.lua`; Test `nvim/tests/test_plugins.lua`

**Interfaces:**
- `editing.lua`: tpope `vim-obsession, vim-characterize, vim-unimpaired, vim-fugitive, vim-repeat, vim-commentary, vim-vinegar, vim-surround, vim-abolish`; `nelstrom/vim-visual-star-search`, `bkad/CamelCaseMotion`, `dhruvasagar/vim-table-mode`, `yssl/QFEnter`, `lambdalisue/vim-suda`, `sirtaj/vim-openscad`. Not: vim-sensible, cd-hook, vim-javascript, typescript-vim, vim-hcl, vim-systemd-syntax.
- `tools.lua`: `skywind3000/asyncrun.vim`, `vim-test/vim-test` (`vim.g['test#strategy'] = 'asyncrun'`), `junegunn/fzf.vim` with dependency `junegunn/fzf`; in its `config`, define `:Files`, `:Colors`, `:Rg`, `:Ra` exactly as in `.vimrc` lines 268–287 (via `vim.cmd` with the same Vimscript).
- `mine.lua`: `raspine/vim-{target,testdog,breakgutter,git-project,code-runner,xc,smart-idf-button,fswitch}`.
- `ui.lua` (colors part): `kristijanhusak/vim-hybrid-material` with `priority = 1000`, config `colorscheme hybrid_material` + `background=dark`; `altercation/vim-colors-solarized`. lualine added in Task 10.
- All plugins `lazy = false`.

- [ ] **Step 1: Write failing test** asserting: `vim.fn.exists(':' .. c) == 2` for `G, Obsession, AsyncRun, AsyncStop, Files, Rg, Ra, Colors, TestNearest, TableModeToggle, SudaWrite, FSHere, BreakpointSet, Abolish`; `vim.fn.exists('*' .. f) == 1` for `FindExeTarget, GP_is_repo, ObsessionStatus, TestCaseArg, GetGdbBreakpointArgs`; `vim.g.colors_name == 'hybrid_material'`; `vim.o.background == 'dark'`; `vim.fn.exists(':CocInfo') == 0`.
- [ ] **Step 2: Run** — Expected: FAIL.
- [ ] **Step 3: Implement** the four spec files.
- [ ] **Step 4: Run** `run.sh` (all) — Expected: all pass.
- [ ] **Step 5: Commit** spec files + `lazy-lock.json` — `feat(nvim): add vimscript plugins and colorscheme`

---

### Task 4: Shared ftplugins (guards, setlocal fixes, symlinks)

**Files:**
- Create: `nvim/after/ftplugin/<name>.vim` → relative symlink `../../../ftplugin/<name>.vim` for all 15 files in `ftplugin/`.
- Modify: `ftplugin/cpp.vim`, `c.vim`, `javascript.vim`, `typescript.vim`, `cmake.vim`, `html.vim`, `json.vim`, `lua.vim`, `sh.vim`, `vim.vim`. Do **not** touch `xc.vim`.
- Test: `nvim/tests/test_ftplugin.lua`, `nvim/tests/vim_regression.sh`

Changes (spec "Shared ftplugin changes"):
- `cpp.vim`: wrap the three `airline#…` lines in `if !has('nvim') … endif`; `lt s:file_path` → `let s:file_path`; replace the fold block with `if has('nvim')` → `setlocal foldmethod=expr foldexpr=v:lua.vim.treesitter.foldexpr()` `else` → `setlocal foldmethod=syntax`, keeping `foldnestmax=1 foldenable foldlevel=1` for both.
- `c.vim`: same fold guard; `set` → `setlocal`.
- `javascript.vim`, `typescript.vim`: `if !has('nvim')` around the `Prettier` command; `set` → `setlocal`.
- `cmake, html, json, lua, sh, vim`: `set`/`:set` → `setlocal`.

- [ ] **Step 1: Write failing test `test_ftplugin.lua`**
  - `cpp loads cleanly`: `vim.v.errmsg=''`, `:edit` fixture `sample.cpp`; `T.eq(vim.v.errmsg, '')`; `T.eq(vim.fn.exists('*CMakeStat'), 1)`; `T.eq(vim.wo.foldmethod, 'expr')`; `T.eq(vim.bo.expandtab, true)`; `T.eq(vim.fn.maparg('<F5>','n') ~= '', true)`.
  - `c fold expr`: open `sample.c` → `foldmethod == 'expr'`, `vim.bo.expandtab == false`.
  - `sh settings stay local`: open `sample.sh` → `vim.bo.shiftwidth == 2`, `foldmethod == 'marker'`; then `:enew` → `vim.bo.shiftwidth == 8`, `vim.wo.foldmethod == 'manual'`.
  - `ts/js no coc Prettier`: open `sample.ts` → errmsg empty.
  - `xc loads`: open `sample.xc` → errmsg empty, `vim.bo.filetype == 'xc'`.
- [ ] **Step 2: Write `vim_regression.sh`** — for each fixture: `vim -N -u ~/.vimrc -i NONE -es -c 'set nomore' -c "edit $f" -c 'if v:errmsg != "" | echo v:errmsg | cquit 1 | endif' -c 'qa!'`; exits non-zero on the first failure, printing the file and message.
- [ ] **Step 3: Run both** — Expected: `test_ftplugin.lua` FAILS (no symlinks yet: `CMakeStat` missing, shiftwidth leaks / airline error); `vim_regression.sh` passes (baseline).
- [ ] **Step 4: Create symlinks and apply the ftplugin changes.**
- [ ] **Step 5: Run** `run.sh` (all) and `vim_regression.sh` — Expected: all pass.
- [ ] **Step 6: Commit** `nvim/after`, the 10 modified ftplugins (check `git diff --cached --name-only` excludes `xc.vim`), tests — `feat(nvim): share ftplugins with guards; fix setlocal leaks and cpp_format typo`

---

### Task 5: Functions and autocmds

**Files:** Modify `nvim/lua/config/functions.lua`, `nvim/lua/config/autocmds.lua`; Test `nvim/tests/test_functions.lua`

**Interfaces (module `config.functions`, returned table `M`):**
- `M.init_workspace()` — port of `InitWorkspace()`; if `vim.fn.GP_is_repo() == 0` → `vim.notify('Not a git repo', vim.log.levels.WARN)` and return (no error). Guards `vim.fn.exists('*GP_is_repo') == 1` so it is safe before plugins load.
- `M.smart_save()` — `:Gwrite` if `exists(':Gwrite') == 2` and the buffer is in a git repo (`vim.fn.FugitiveGitDir() ~= ''`; deliberate fix — `.vimrc` calls `:Gwrite` unconditionally, which errors outside a repo), else `:update`; then append ctags if `.tags` readable.
- `M.delete_hidden_buffers()`, `M.delete_branch(branch: string)`, `M.wipe_reg()` — ports.
- `M.cd_work(dir: string)` — `:cd dir` only if `vim.fn.isdirectory(vim.fn.expand(dir)) == 1`.
- User commands: `:DeleteBranch {branch}`, `:WipeReg`. Also define global Vimscript-callable wrappers `InitWorkspace`, `SmartSave`, `DeleteHiddenBuffers` via `vim.cmd` functions calling `v:lua.require'config.functions'.…` so existing `.vimrc`-style `:call` usage keeps working.
- `autocmds.lua` (augroup `MyAutoCommands`, clear=true): `VimEnter` → `M.cd_work('~/work')`; `BufNewFile,BufRead` `*.tid`→markdown, `*.js.tid`→javascript, `*.ino`→c; `DirChanged` with pattern `global` → `M.init_workspace()`; `QuickFixCmdPost *` → `asyncrun#quickfix_toggle(8, 1)` (guarded by `exists('*asyncrun#quickfix_toggle')`); `FileType fugitive` → buffer map `q` → `:q<cr>:wincmd p<cr>`. Augroup `Binary`: the `.vimrc` `*.bin` xxd sequence (BufReadPre bin=1; BufReadPost `%!xxd`, ft=xxd; BufWritePre `%!xxd -r`; BufWritePost `%!xxd`, nomod).

- [ ] **Step 1: Write failing tests**
  - `cd_work ignores missing dir`: `M.cd_work('/nonexistent/xyz')` → no error, cwd unchanged.
  - `cd into non-repo warns, not errors`: capture `vim.notify` (stub); `:cd` a fresh `vim.fn.tempname()` dir → errmsg empty, stub received `'Not a git repo'` at WARN.
  - `ino is c`, `tid is markdown`, `js.tid is javascript`: edit temp files with those names → filetype.
  - `bin roundtrip`: write bytes `\0\1\2\255abc\n` to temp `x.bin` with `io.open(...,'wb')`, `:edit` it, `T.eq(vim.bo.filetype,'xxd')`, `:write`, read bytes back → identical.
  - `delete_hidden_buffers`: `:badd` a temp file, call → `vim.fn.bufexists(name) == 0`; current buffer survives.
  - `smart_save outside git`: edit temp file, set a line, `M.smart_save()` → file on disk contains the line.
  - `commands exist`: `DeleteBranch`, `WipeReg`; `vim.fn.exists('*InitWorkspace') == 1`.
- [ ] **Step 2: Run** — Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** `run.sh` (all) — Expected: all pass.
- [ ] **Step 5: Commit** — `feat(nvim): port functions and autocmds`

---

### Task 6: Keymaps

**Files:** Modify `nvim/lua/config/keymaps.lua`; Test `nvim/tests/test_keymaps.lua`, `nvim/tests/mapdiff.sh`, `nvim/tests/mapdiff-allow.txt`

**Interfaces:** Consumes `config.functions` (`smart_save`, `delete_hidden_buffers`, `init_workspace`, `wipe_reg`). Mappings copied from `.vimrc` lines 26–28, 46–47, 254, 259–267, 314–471 with the same modes and remap-ness (`map`→`remap=true`, `noremap`→default). Exceptions: no `Y`; `w!!` becomes `vim.cmd('cnoreabbrev w!! SudaWrite')`; add `<leader>en` → `<C-w><C-v><C-l>:e ~/dotFiles/nvim/init.lua<cr>`; `<leader>v<space>`, `<leader>ww`, `<C-s>` call the Lua functions. coc-backed maps (`<leader>o/O/f/a/rn…`) are **not** here — Task 8.

- [ ] **Step 1: Write failing `test_keymaps.lua`** — table of `{mode, lhs, expected_rhs_substring}`, assert `vim.fn.maparg(lhs, mode)` contains it, for at least: `n Q <Nop>`, `n / /\v`, `x / /\v`, `n <F6> AsyncStop`, `n QF Files`, `n QB Buffers`, `n S <Plug>Stamp`, `n x <Plug>CamelCaseMotion_w`, `x <C-c> "+y`, `i <C-v> "+P`, `n <leader>h ^`, `n <leader>tl tabnew`, `n <leader>gg :G<CR>`, `n <leader>ss %s`, `n <leader>en init.lua`, `n <leader>ev .vimrc`, `n <space> <C-W>`, `n <C-s>` (non-empty), `n <F11> list!`, `n <leader>ns solarized`; and `vim.fn.maparg('Y','n') == 'y$'` (Neovim default, unchanged).
- [ ] **Step 2: Write `mapdiff.sh`** — dump LHS of `n x o i c` mappings from `vim -u ~/.vimrc` and from `nvim --headless` (both via `redir` of `:silent verbose map` / `map!`; normalise with `sed` to `mode lhs` lines, drop `<Plug>`/`<SNR>` lhs), compute `vim − nvim`, subtract `mapdiff-allow.txt`, print remainder, exit 1 if non-empty. Allowlist contains only documented spec exceptions — each line with a `#` reason.
- [ ] **Step 3: Run** both — Expected: FAIL.
- [ ] **Step 4: Implement `keymaps.lua`.**
- [ ] **Step 5: Run** `run.sh` (all) — Expected pass. `mapdiff.sh` — Expected: remaining diff only coc maps (`[g ]g gd gy gr K <leader>rn <leader>f <leader>a <leader>ac <leader>qf <leader>o <leader>O if af <Tab>`), which Tasks 7 (`if`/`af`) and 8 (the rest) resolve. Do not allowlist them.
- [ ] **Step 6: Commit** — `feat(nvim): port keymaps; add mapping diff check`

---

### Task 7: Treesitter

**Files:** Create `nvim/lua/plugins/treesitter.lua`; Test `nvim/tests/test_treesitter.lua`

**Interfaces:** nvim-treesitter `branch='main'`, `build=':TSUpdate'`, `lazy=false`; on setup `require('nvim-treesitter').install({ c, cpp, python, javascript, typescript, tsx, json, lua, bash, cmake, html, css, hcl, make, markdown, markdown_inline, vim, vimdoc, gitcommit, diff })`; `FileType` autocmd for those filetypes (filetype names, e.g. `sh`, `typescriptreact`) → `pcall(vim.treesitter.start)`. nvim-treesitter-textobjects `branch='main'`: `if`/`af` in `x`,`o` → `select_textobject('@function.inner'/'@function.outer', 'textobjects')`.

- [ ] **Step 1: Write failing test** — for `sample.{c,cpp,py,lua,ts,sh,json}`: after `:edit`, `T.ok(vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()] ~= nil)`; for `sample.xc`: highlighter nil and `vim.bo.syntax == 'xc'`; `maparg('af','o') ~= ''`, `maparg('if','x') ~= ''`; in `sample.lua` with cursor inside the function body, `normal daf` removes the function (line count decreases by the function's line count).
- [ ] **Step 2: Run** — FAIL. **Step 3:** Implement; run `nvim --headless "+Lazy! sync" +qa` then a headless parser install that waits (`require('nvim-treesitter').install(...):wait(300000)`).
- [ ] **Step 4: Run** `run.sh` (all) — Expected: pass (Task 4's `foldmethod == 'expr'` still holds).
- [ ] **Step 5: Commit** — `feat(nvim): treesitter highlighting and textobjects`

---

### Task 8: LSP

**Files:** Create `nvim/lua/plugins/lsp.lua`; Test `nvim/tests/test_lsp.lua`

**Interfaces:**
- Plugins: `neovim/nvim-lspconfig`, `mason-org/mason.nvim`, `mason-org/mason-lspconfig.nvim` with `ensure_installed = { 'ts_ls','eslint','basedpyright','lua_ls','bashls','neocmakelsp','jsonls' }`, `automatic_enable = true`. Separately `vim.lsp.enable('clangd')`.
- `lua_ls` settings: `Lua.workspace.library = vim.api.nvim_get_runtime_file('', true)`, `diagnostics.globals = {'vim'}`.
- `vim.diagnostic.config({ virtual_text = true, signs = true })`.
- At load: delete global normal maps `grn grr gra gri grt gO` and `x gra` (`pcall(vim.keymap.del, …)`).
- `LspAttach` autocmd → buffer-local maps per spec LSP table. `<leader>f` maps only if the buffer has no existing buffer-local/`<F…>`-style `<leader>f` from `cpp.vim` (`maparg('<leader>f','n')` does not contain `MyClangFormat`). `<leader>qf` → `code_action({ context = { only = {'quickfix'} }, apply = true })`. `<leader>o` → `vim.lsp.buf.document_symbol()`; `<leader>O` → `vim.lsp.buf.workspace_symbol()`. `<Tab>` n/x → only if `vim.lsp.buf.selection_range ~= nil`, mapped to `selection_range(1)` (x: also `<S-Tab>` → `-1`).
- `CursorHold`/`CursorMoved` buffer autocmds → `document_highlight` / `clear_references` when `client:supports_method('textDocument/documentHighlight')`.
- eslint client attach → `BufWritePre` buffer autocmd → `:LspEslintFixAll` if that command exists.
- User commands: `:Format` → `vim.lsp.buf.format()`; `:OR` → `code_action({ context={only={'source.organizeImports'}}, apply=true })`; `:Prettier` → `!npx prettier --write %` then `:edit`.

- [ ] **Step 1: Write failing test** — helper `attach(fixture, name)`: `:edit`, `vim.wait(30000, function() return #vim.lsp.get_clients({bufnr=0, name=name}) > 0 end)`. Assert attach for `sample.cpp/clangd`, `sample.ts/ts_ls`, `sample.py/basedpyright`, `sample.lua/lua_ls`, `sample.sh/bashls`, `sample.json/jsonls`, `CMakeLists.txt/neocmakelsp`. In the `sample.lua` buffer: `maparg('gd','n')`, `gy gr [g ]g <leader>rn <leader>a` non-empty; `maparg('grn','n') == ''`; commands `Format OR Prettier` exist. In `sample.cpp`: `maparg('<leader>f','n')` contains `MyClangFormat`. `sample.xc`: no clients, errmsg empty.
- [ ] **Step 2: Run** — FAIL. **Step 3:** Implement, then let mason finish installing: `nvim --headless -c 'lua vim.wait(300000, function() return #require("mason-registry").get_installed_package_names() >= 7 end)' -c qa`.
- [ ] **Step 4: Run** `run.sh` (all) + `mapdiff.sh` — Expected: tests pass; mapdiff remainder at most `<Tab>` (if selection range unavailable) and `w!!` — add exactly those to `mapdiff-allow.txt` with reasons; mapdiff exits 0.
- [ ] **Step 5: Commit** — `feat(nvim): native LSP with mason, coc-equivalent mappings`

---

### Task 9: Completion and Copilot

**Files:** Create `nvim/lua/plugins/completion.lua`, `nvim/lua/plugins/copilot.lua`; Test `nvim/tests/test_completion.lua`

**Interfaces:**
- `saghen/blink.cmp` (`version = '1.*'`): sources `lsp, path, snippets, buffer`; `signature = { enabled = true }`; `enabled = function() return not vim.tbl_contains({'markdown','copilot-chat'}, vim.bo.filetype) end`; keymap preset `none` with `['<Tab>'] = { copilot_accept, 'select_next', 'fallback' }`, `['<S-Tab>'] = {'select_prev','fallback'}`, `['<C-space>'] = {'show'}`, `['<CR>'] = {'accept','fallback'}`, where `copilot_accept` = `function() local ok, s = pcall(require,'copilot.suggestion'); if ok and s.is_visible() then s.accept(); return true end end`.
- `zbirenbaum/copilot.lua`: `suggestion = { enabled = true, auto_trigger = true, keymap = { accept = false, next = '<M-]>', prev = '<M-[>', dismiss = '<C-]>' } }`, `panel = { enabled = false }`, `event = 'InsertEnter'`.
- `CopilotC-Nvim/CopilotChat.nvim` with dependency `nvim-lua/plenary.nvim`; `cmd = 'CopilotChatOpen'`; global map `n <leader>cp` → `:CopilotChatOpen<CR>`.

- [ ] **Step 1: Write failing tests**
  - `tab falls back to literal tab`: new buffer, `setlocal noexpandtab`, `vim.api.nvim_feedkeys(vim.keycode('i<Tab>x<Esc>'), 'xt', false)` → line `"\tx"`. Repeat with `expandtab sw=4 ts=4 sts=4` → `"    x"`.
  - `blink disabled in markdown`: edit `sample.md` → `require('blink.cmp.config').enabled()` (or the configured function) returns false; in `sample.lua` true.
  - `leader cp`: `maparg('<leader>cp','n')` contains `CopilotChatOpen`; `vim.fn.exists(':CopilotChatOpen') == 2`.
  - `copilot module available`: `pcall(require,'copilot.suggestion')` is true after `:doautocmd InsertEnter`.
- [ ] **Step 2: Run** — FAIL. **Step 3:** Implement. **Step 4:** Run `run.sh` (all) — Expected: pass.
- [ ] **Step 5: Commit** — `feat(nvim): blink completion, copilot.lua, CopilotChat`

---

### Task 10: lualine

**Files:** Modify `nvim/lua/plugins/ui.lua`; Test `nvim/tests/test_ui.lua`

**Interfaces:** `nvim-lualine/lualine.nvim`, `options.theme = 'auto'`; sections per spec UI: `lualine_a = {{'branch', fmt = function(s) return s:sub(1,20) end}}`; `lualine_b = { cmake_component }` where `cmake_component()` returns `vim.fn.exists('*CMakeStat') == 1 and vim.fn.CMakeStat() or ''`; `lualine_c = {'filename'}`; `lualine_x = { {'encoding', cond = enc_not_utf8}, {'fileformat', cond = ff_not_unix}, 'filetype' }`; `lualine_y = {}`; `lualine_z = { obsession_component, 'progress', 'location' }` with `obsession_component()` returning `vim.fn.exists('*ObsessionStatus') == 1 and vim.fn.ObsessionStatus('$','') or ''`; `tabline = { lualine_a = {{'buffers', mode = 0, path = 0}} }`. Expose the three helper functions as `require('config.statusline')` (new file `nvim/lua/config/statusline.lua`) so they are testable.

- [ ] **Step 1: Write failing test** — `require('lualine')` loads; `vim.o.showtabline == 2`; `require('config.statusline').cmake()` returns `''` in a plain buffer and a string (no error) after editing `sample.cpp`; `.obsession()` returns `''` without an active session; `normal \ns` → `vim.g.colors_name == 'solarized'` and `background == 'light'`; `normal \nm` back → `hybrid_material`/`dark`; errmsg empty.
- [ ] **Step 2: Run** — FAIL. **Step 3:** Implement. **Step 4:** Run `run.sh` (all) — pass.
- [ ] **Step 5: Commit** — `feat(nvim): lualine matching airline layout`

---

### Task 11: install.sh, tmux, final verification

**Files:** Modify `install.sh`, `.tmux.conf`

Changes: add `neovim tree-sitter-cli xclip` to the pacman package line; after the vim section add a `# neovim` block with `clever_ln_s ~/dotFiles/nvim ~/.config/nvim`; fix `~/dotFiles/after/ftplugin/c.vim` → `~/dotFiles/ftplugin/c.vim`; `.tmux.conf`: append `set -as terminal-features ",*:RGB"`.

- [ ] **Step 1: Check** — `bash -n install.sh` exits 0; `grep -n 'dotFiles/nvim ~/.config/nvim' install.sh` matches; `grep -n 'dotFiles/after/ftplugin' install.sh` prints nothing; `tmux -f .tmux.conf -L t start-server \; show -s terminal-features \; kill-server` lists `*:RGB`.
- [ ] **Step 2: Full verification** — `nvim/tests/run.sh` (all pass), `nvim/tests/mapdiff.sh` (exit 0), `nvim/tests/vim_regression.sh` (exit 0), `nvim --headless "+checkhealth vim.lsp nvim-treesitter" "+w! $H" +qa` with `H=$(mktemp)`, then `grep -c ERROR "$H"` → 0.
- [ ] **Step 3: Commit** — `feat: install neovim config; tmux truecolor`
- [ ] **Step 4: Hand the manual checklist (spec Testing §5) to the user.** Do not merge `nvim` into `master`; the user does that.
