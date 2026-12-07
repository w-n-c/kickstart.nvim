-- ============================================================
-- NIX LANGUAGE STACK
-- Configuration for the Nix expression language
-- ============================================================

-- `nixd` and `alejandra` are not Mason packages (`nixd` is absent from the
-- registry entirely), so they are installed with Nix itself and found on $PATH:
--   home.packages = with pkgs; [ nixd alejandra ];
--   nix profile install nixpkgs#nixd nixpkgs#alejandra   # stopgap

-- 1. Language server: nixd
-- Defaults already resolve `pkgs.*` from `import <nixpkgs> { }`. Once the
-- home-manager flake builds, add this for `programs.*` / `services.*`:
vim.lsp.config('nixd', {
  options = { ['home-manager'] = { expr = '(builtins.getFlake "/home/w-n-c/.config/home-manager").homeConfigurations."w-n-c".options' } },
  on_init = function(client)
    -- Formatting is owned by conform below, not by nixd.
    client.server_capabilities.documentFormattingProvider = false
  end,
})
vim.lsp.enable 'nixd'

-- 2. Treesitter parser
require('nvim-treesitter').install { 'nix' }

-- 3. Conform formatters: whichever of these is installed wins
local ok_conform, conform = pcall(require, 'conform')
if ok_conform then conform.formatters_by_ft.nix = { 'alejandra', 'nixfmt', stop_after_first = true } end
