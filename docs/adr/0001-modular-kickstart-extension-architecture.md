# ADR 0001: Modular Kickstart Extension Architecture

We decided to decouple custom language ecosystems into `lua/custom/plugins/` (specifically `web.lua` and `lisp.lua`) while keeping `init.lua` aligned with upstream Kickstart core. Language-specific treesitter parsers and conform formatters are registered from these custom modules, and `mini.ai` is scoped via buffer-local disabling for Lisp filetypes rather than disabled globally.

This isolates user customizations behind the Kickstart custom extension point, ensuring future upstream bug fixes and refactors can be pulled or patched cleanly without merge conflicts in user code.
