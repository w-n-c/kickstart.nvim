## Agent skills

### Issue tracker

Local markdown files under `.scratch/`. See `docs/agents/issue-tracker.md`.

### Checks

`scripts/run-tests.sh` (startup smoke + specs in `tests/`). CI runs it on PRs to `main`.

### Editing map

`init.lua` is upstream Kickstart in numbered `SECTION` blocks (6 = LSP/mason, 7 = conform). Personal code lives in `lua/custom/plugins/`, one language stack per file. Upstream files (`init.lua`, `.stylua.toml`, `.github/workflows/stylua.yml`) stay as upstream wrote them; this fork's checks live in `.github/workflows/check.yml`.

### Nix

Nix tools come from Nix, not Mason. See `docs/nix-toolchain.md`.

### Review

`CODING_STANDARDS.md`.

### Triage labels

Default 5-role triage vocabulary. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context layout (`GLOSSARY.md` + `docs/adr/`). See `docs/agents/domain.md`.
