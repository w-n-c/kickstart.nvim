# Coding standards

Rules the reviewer enforces. Every one is a judgement call; anything mechanical
belongs in a lint rule or CI job instead (`scripts/run-tests.sh`,
`stylua --check`).

## Custom plugin modules

- One module per language stack, at `lua/custom/plugins/<language>.lua`: its
  language server, its treesitter parsers, its formatters. Nothing else.
- Target 20–40 lines including comments. A setting that needs a third-party
  source dive to justify is a setting nobody asked for: ship the verified
  minimum and leave the rest as one commented line naming the condition that
  unlocks it.
- Say where each external binary comes from (Nix, Mason, the project) in a
  comment. The editor cannot tell, and the next reader looks in the wrong place.
- `init.lua` keeps the upstream Kickstart shape. Personal behaviour enters
  through the custom extension point.
- Upstream-owned files stay as upstream wrote them: `init.lua`, `.stylua.toml`,
  `.github/workflows/stylua.yml`. A check this fork needs goes in
  `.github/workflows/check.yml` or `lua/custom/`, so pulling upstream stays
  conflict-free. Edit an upstream file only when the fix cannot live anywhere
  else, and say why in the commit.

## Verification

- Every change under `lua/` leaves `scripts/run-tests.sh` green. CI runs it, plus
  `stylua --check`, on every PR to `main`.
- New editor behaviour gets a spec in `tests/`. Assert the resolved state — which
  client attached, which formatter is registered, which options a buffer ended
  with — not the code path that produced it.
- A spec that needs an external binary skips its runtime check when that binary
  is absent, so the suite still runs where it is not installed.
