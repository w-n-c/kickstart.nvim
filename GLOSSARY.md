# Glossary

Domain vocabulary for managing kickstart.nvim configuration and upstream synchronizations.

### Kickstart Core
The baseline Neovim starter configuration provided by `nvim-lua/kickstart.nvim` (`init.lua` and `lua/kickstart/plugins/`). Intentionally kept close to upstream to ensure easy tracking of upstream fixes.

### Custom Extension Point
The `lua/custom/` directory and its modules (loaded via `lua/custom/plugins/`). Serves as the primary seam separating user customizations from Kickstart Core so upstream syncs never produce merge conflicts in user code.

### Language Stack
A cohesive configuration module grouping all tools for a language or family of languages (package specs via `vim.pack.add`, LSP servers, treesitter parsers, formatters, and domain-specific keymaps).

### Upstream Ingestion Policy
The policy for integrating changes from `upstream/master`:
1. **Auto-approved**: Upstream improvements and bug fixes that do not touch or contradict user customizations are accepted automatically.
2. **Explicit Decision**: Upstream changes that touch areas where personal customizations exist (such as LSP setups, keymaps, or plugin configurations) require side-by-side comparison and explicit user approval before applying.
