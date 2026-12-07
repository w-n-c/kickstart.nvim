-- ============================================================
-- INDENTATION CONVENTIONS
-- Personal default: hard tabs at depth 4 (moved off GitHub's tab rendering).
-- Language overrides: web = tabs/2, Java = spaces/4 (JetBrains default),
-- Lisp family = tabs/2.
-- An existing file's own convention and depth always win, and `.editorconfig`
-- wins over everything.
--
-- Lives at the Custom Extension Point so Kickstart Core stays upstream-clean.
-- See `.scratch/indentation-conventions/spec.md`.
-- ============================================================

-- Fallback applied globally, so filetypes we do not name here still inherit it.
-- Filetypes whose own ftplugin defines indentation (e.g. Python) override it
-- buffer-locally on FileType and are deliberately left alone.
local DEFAULT = { expandtab = false, depth = 4 }

local TABS_2 = { expandtab = false, depth = 2 }
local SPACES_2 = { expandtab = true, depth = 2 }
local SPACES_4 = { expandtab = true, depth = 4 }

-- Buffer-local overrides, applied on FileType.
local BY_FILETYPE = {
  -- Web: hard tabs, depth 2
  javascript = TABS_2,
  javascriptreact = TABS_2,
  typescript = TABS_2,
  typescriptreact = TABS_2,
  astro = TABS_2,
  svelte = TABS_2,
  vue = TABS_2,
  html = TABS_2,
  css = TABS_2,
  scss = TABS_2,
  less = TABS_2,
  json = TABS_2,
  jsonc = TABS_2,

  -- YAML forbids tab indentation, so it must stay spaces
  yaml = SPACES_2,

  -- Nix does not treat tabs as indentation
  nix = SPACES_2,

  -- Java: spaces, depth 4 — do not fight the IntelliJ default
  java = SPACES_4,

  -- Lisp family: hard tabs, depth 2
  clojure = TABS_2,
  fennel = TABS_2,
  racket = TABS_2,
  scheme = TABS_2,
  lisp = TABS_2,
}

-- Global fallback. Buffers created before any FileType inherit these; language
-- ftplugins and .editorconfig still override buffer-locally.
vim.o.expandtab = DEFAULT.expandtab
vim.o.shiftwidth = DEFAULT.depth
vim.o.tabstop = DEFAULT.depth
vim.o.softtabstop = DEFAULT.depth

---@param buf integer
---@param style { expandtab: boolean, depth: integer }
local function set_indent(buf, style)
  vim.bo[buf].expandtab = style.expandtab
  vim.bo[buf].shiftwidth = style.depth
  vim.bo[buf].tabstop = style.depth
  vim.bo[buf].softtabstop = style.depth
end

---True when `.editorconfig` has declared an indent property for this buffer.
---Neovim applies editorconfig after ftplugins and FileType autocmds, so on a
---first open this is normally still false and editorconfig simply overrides us
---afterwards; the guard stops a later re-application (e.g. `:setfiletype`)
---from trampling an editorconfig-owned buffer.
---@param buf integer
---@return boolean
local function editorconfig_owns(buf)
  local editorconfig = vim.b[buf].editorconfig
  if not editorconfig then return false end
  return editorconfig.indent_style ~= nil or editorconfig.indent_size ~= nil or editorconfig.tab_width ~= nil
end

---Apply the configured style for `ft` to buffer `buf`.
---
---A FileType autocmd can run after `guess-indent`'s BufReadPost, which would
---otherwise clobber a detected file. Re-running `set_from_buffer` after our
---default lets an existing file's convention and depth win; for a new (empty)
---buffer detection yields nothing and our default stands.
---
---@param buf integer
---@param ft string
local function apply(buf, ft)
  local style = BY_FILETYPE[ft]
  if not style or editorconfig_owns(buf) then return end

  set_indent(buf, style)

  local ok, guess_indent = pcall(require, 'guess-indent')
  if ok then guess_indent.set_from_buffer(buf, true, true) end
end

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('custom_indentation', { clear = true }),
  callback = function(args) apply(args.buf, args.match) end,
})
