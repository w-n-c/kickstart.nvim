-- ============================================================
-- PERSONAL NOTES & CHEATSHEET SHORTCUTS
-- Direct access to your reference doc from anywhere
-- ============================================================

-- Keymap: <leader>on ([O]pen [N]otes)
vim.keymap.set(
  'n',
  '<leader>on',
  function() vim.cmd.edit(vim.fs.joinpath(vim.fn.stdpath 'config', 'doc', 'notes.md')) end,
  { desc = '[O]pen personal [N]otes' }
)

-- User Command: :Notes
vim.api.nvim_create_user_command(
  'Notes',
  function() vim.cmd.edit(vim.fs.joinpath(vim.fn.stdpath 'config', 'doc', 'notes.md')) end,
  { desc = 'Open personal notes & cheatsheet' }
)
