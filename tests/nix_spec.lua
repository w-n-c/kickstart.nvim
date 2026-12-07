-- Headless integration spec for the Nix language stack.
--
-- Run via `scripts/run-tests.sh`, or directly:
--   nvim --headless -c 'luafile tests/nix_spec.lua'
--
-- Checks what `lua/custom/plugins/nix.lua` wires: nixd registered and rooted at
-- the flake, conform owning Nix formatting, and the treesitter parser installed.
-- Runtime checks skip when the Nix-provided binaries are absent, so the suite
-- still runs on a machine or CI image without Nix.
--
-- Exit code 0 = all checks passed, 1 = at least one failed.

local dir = vim.fn.tempname()
vim.fn.mkdir(dir, 'p')
local flake = dir .. '/flake.nix'
vim.fn.writefile({ '{ pkgs ? import <nixpkgs> { } }: { env = pkgs.hello; }' }, flake)

local failures = 0
local checks = 0
local skipped = 0

local function check(ok, name, detail)
  checks = checks + 1
  if ok then
    print('ok   - ' .. name)
  else
    failures = failures + 1
    print('FAIL - ' .. name)
    if detail then print('       ' .. tostring(detail)) end
  end
end

local function skip(name, why)
  skipped = skipped + 1
  print('skip - ' .. name .. ' (' .. why .. ')')
end

-- Configuration is always checkable, binaries or not.
local nixd = vim.lsp.config['nixd']
check(nixd ~= nil, 'nixd config registered')
check(nixd ~= nil and vim.tbl_contains(nixd.filetypes or {}, 'nix'), 'nixd claims the nix filetype')

local conform = require 'conform'
local formatters = conform.formatters_by_ft.nix
check(type(formatters) == 'table' and formatters[1] == 'alejandra', 'conform registers alejandra for nix', formatters and vim.inspect(formatters))

-- `get_installed` returns a list of names, not a set keyed by name.
check(vim.tbl_contains(require('nvim-treesitter').get_installed 'parsers', 'nix'), 'nix treesitter parser installed')

vim.cmd('silent! edit! ' .. vim.fn.fnameescape(flake))
check(vim.bo.filetype == 'nix', 'flake.nix resolves to the nix filetype')

if vim.fn.executable 'nixd' == 0 then
  skip('nixd attaches at the flake root', 'nixd not on $PATH')
else
  local attached = vim.wait(30000, function() return #vim.lsp.get_clients { name = 'nixd' } > 0 end, 200)
  check(attached, 'nixd attaches to a nix buffer')
  if attached then
    local client = vim.lsp.get_clients({ name = 'nixd' })[1]
    check(client.root_dir == dir, 'nixd roots at the flake.nix directory', 'root_dir=' .. tostring(client.root_dir))
    -- conform formats Nix, so nixd's own formatter stays off.
    check(not client.server_capabilities.documentFormattingProvider, 'nixd leaves formatting to conform')
  end
end

if vim.fn.executable 'alejandra' == 0 then
  skip('alejandra is available', 'alejandra not on $PATH')
else
  local info = conform.get_formatter_info('alejandra', vim.api.nvim_get_current_buf())
  check(info.available, 'alejandra is available', info.available_msg)
end

print(('\n%d checks, %d failures, %d skipped'):format(checks, failures, skipped))
vim.fn.delete(dir, 'rf')
if failures > 0 then
  vim.cmd 'cquit 1'
else
  vim.cmd 'quit'
end
