-- ============================================================
-- WEB LANGUAGE STACK
-- Plugins and configuration for TypeScript, JavaScript, Astro, Svelte, HTML, CSS
-- ============================================================

local function gh(repo) return 'https://github.com/' .. repo end

-- 1. Plugin specifications
vim.pack.add { gh 'pmizio/typescript-tools.nvim' }

-- 2. TypeScript Tools setup
-- `tsserver_plugins` entries are forwarded to tsserver as `--globalPlugins` and
-- resolved against the project's own node_modules, so they must actually be
-- installed there. `@astrojs/ts-plugin` and `typescript-svelte-plugin` only
-- matter for `.ts` files that import `.astro`/`.svelte` components, and the
-- Svelte one belongs inside the Svelte language server, not vanilla tsserver;
-- the `astro` and `svelte` servers below already handle those file types.
require('typescript-tools').setup {
  filetypes = {
    'javascript',
    'javascriptreact',
    'typescript',
    'typescriptreact',
  },
  settings = {
    -- Only list plugins installed in the project, e.g.
    -- { '@styled/typescript-styled-plugin' }
    tsserver_plugins = {},
  },
}

-- 3. Language Server configurations for Astro and Svelte
vim.lsp.config('astro', {
  before_init = function(_, config)
    local ok, typescript = pcall(require, 'mason-lspconfig.typescript')
    if ok then
      local install_dir = vim.fn.expand '$MASON/packages/astro-language-server'
      config.init_options = config.init_options or {}
      config.init_options.typescript = config.init_options.typescript or {}
      config.init_options.typescript.tsdk = typescript.resolve_tsdk(install_dir, config.root_dir)
    end
  end,
})
vim.lsp.enable 'astro'

vim.lsp.config('svelte', {})
vim.lsp.enable 'svelte'

-- 4. Treesitter parsers for web languages
require('nvim-treesitter').install {
  'astro',
  'css',
  'html',
  'javascript',
  'svelte',
  'tsx',
  'typescript',
}

-- 5. Conform formatters registration
local ok_conform, conform = pcall(require, 'conform')
if ok_conform then
  local prettier = { 'prettierd', 'prettier', stop_after_first = true }
  local web_filetypes = {
    'javascript',
    'javascriptreact',
    'typescript',
    'typescriptreact',
    'astro',
    'svelte',
    'html',
    'css',
  }
  for _, ft in ipairs(web_filetypes) do
    conform.formatters_by_ft[ft] = prettier
  end
end
