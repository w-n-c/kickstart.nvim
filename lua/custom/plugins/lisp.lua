-- ============================================================
-- LISP LANGUAGE STACK
-- Plugins and configuration for Lisp, Racket, Scheme, SICP
-- ============================================================

local function gh(repo) return 'https://github.com/' .. repo end

-- 1. Plugin specifications
vim.pack.add {
  gh 'Olical/conjure',
  gh 'PaterJason/cmp-conjure',
  gh 'saghen/blink.compat',
  gh 'julienvincent/nvim-paredit',
}

-- 2. Treesitter parsers for Lisp
require('nvim-treesitter').install { 'racket', 'scheme' }

-- 3. Racket LSP setup (bypassing Mason)
local capabilities = require('blink.cmp').get_lsp_capabilities()
vim.lsp.config('racket_langserver', {
  capabilities = capabilities,
})
vim.lsp.enable 'racket_langserver'

-- Helper user command to install/update sicp & racket-langserver asynchronously
vim.api.nvim_create_user_command('RacketInstallPackages', function()
  if vim.fn.executable 'raco' ~= 1 then
    vim.notify('raco not found on PATH. Please install Racket first.', vim.log.levels.ERROR)
    return
  end
  vim.notify('Installing sicp and racket-langserver in background...', vim.log.levels.INFO)
  vim.system({ 'raco', 'pkg', 'install', '--auto', '--skip-installed', 'sicp', 'racket-langserver' }, {}, function(obj)
    if obj.code == 0 then
      vim.schedule(function()
        vim.notify('Racket packages (sicp, racket-langserver) installed successfully! Starting LSP...', vim.log.levels.INFO)
        vim.lsp.enable 'racket_langserver'
      end)
    else
      vim.schedule(function() vim.notify('Failed to install Racket packages: ' .. (obj.stderr or ''), vim.log.levels.ERROR) end)
    end
  end)
end, { desc = 'Install or update sicp and racket-langserver via raco' })

-- 4. Paredit structural editing
local lisp_fts = { 'clojure', 'fennel', 'racket', 'scheme' }
local paredit = require 'nvim-paredit'
paredit.setup {
  use_default_keys = true,
  filetypes = lisp_fts,
  languages = {
    racket = {
      whitespace_chars = { ' ', ',' },
    },
  },
  keys = {
    ['<localleader>W'] = { paredit.api.wrap_enclosing_form_under_cursor, 'Wrap Form' },
  },
}

-- 5. Scope mini.ai: disable in Lisp buffers so Paredit operators are protected
vim.api.nvim_create_autocmd('FileType', {
  pattern = lisp_fts,
  group = vim.api.nvim_create_augroup('lisp_miniai_disable', { clear = true }),
  callback = function() vim.b.miniai_disable = true end,
})

-- 6. Conjure REPL setup
vim.g['conjure#mapping#doc_word'] = 'K'
vim.api.nvim_create_autocmd('FileType', {
  pattern = lisp_fts,
  group = vim.api.nvim_create_augroup('conjure_setup', { clear = true }),
  callback = function()
    require('conjure.main').main()
    require('conjure.mapping')['on-filetype']()
  end,
})
