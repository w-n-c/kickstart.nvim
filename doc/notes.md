# Personal Neovim Cheatsheet & Notes

## Learning & References
- Lua in Neovim: `:help lua-guide` (or web: https://neovim.io/doc/user/lua-guide.html)
- Search help documentation: `<space>sh`
- Quick run command from comments (e.g. `:help option-list`):
  Yank text, command mode, `<C-r>"`, `<Enter>` (extra leading colon doesn't matter)

---

## TODOs & Explorations
- [ ] Review `mini.nvim` modules
- [x] Configure gitsigns keyboard shortcuts (integrated in-tree)
- [ ] Look at `vim-swap` or `sideways.vim` for rearranging elements in an array
- [ ] Learn Telescope nav
- [x] Refresh on marks and jumplists
- [ ] `<C-n>` and `<C-<space>>`
- [ ] `:abbr`
- [ ] Alt to `<C-[>`
- [ ] `:grep` and `:cn` or something newer?
- [ ] `[` jumps, e.g. `[{` and `[I`
- [ ] Learn about `vim.diagnostic` (top of section 2)

---

## Keybinds & Shortcuts Reference
- `<C-y>`: Select highlighted autocomplete
- Telescope keybinds begin around Section 4 (`<leader>s*`)
- `mx` / `'x`: Set mark `x` / jump to mark `x`
- `[count]<C-o>` / `<C-i>`: Navigate backward / forward in jumplist (`:jumps` to view)
- `<C-6>` / `<C-^>`: Jump to alternate / last buffer
- `]c` / `[c`: Jump to next / previous git change hunk
- **Changelist** (distinct from jumplist):
  - `g;` / `g,`: Move backward / forward in changelist
  - `gi`: Drop straight into last insert mode position
  - `` `. ``: Move to exact character of last change
- `*` / `#`: Search whole word under cursor forward / backward (`g*` / `g#` for partial matches)
- `<C-q>`: Visual block mode
- `:te`: Open terminal
- `{` / `}`: Jump backward / forward across empty lines (paragraphs)
- `<leader>f`: Format buffer via conform (`conform.format { async = true }`)
- `<leader>q`: Diagnostic location list (`vim.diagnostic.setloclist`)
