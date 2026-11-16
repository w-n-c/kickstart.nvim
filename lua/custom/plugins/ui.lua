-- ============================================================
-- WHITESPACE DISPLAY
-- Kickstart Core enables `list` and draws a `»` glyph for every tab. Now that
-- hard tabs are the default indent, that glyph is noise on every indented line,
-- so render a tab as blank and keep only the trailing-space and nbsp markers.
-- Overriding here keeps the upstream `listchars` line untouched.
-- ============================================================

vim.opt.listchars = { tab = '  ', trail = '·', nbsp = '␣' }
