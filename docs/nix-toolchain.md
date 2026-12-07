# Nix toolchain for this editor

Lookups that are expensive to rediscover. The Nix language stack itself lives in
`lua/custom/plugins/nix.lua`; the indentation convention is in
`lua/custom/plugins/indentation.lua`.

## Where the binaries come from

- `nixd` and `alejandra` are installed by Nix, not Mason: `nixd` is absent from
  the Mason registry entirely (the registry offers `nil` and `rnix-lsp` instead).
- They land in `~/.local/state/nix/profiles/profile/bin`, which is already on
  `$PATH` (`~/.nix-profile` points at it). Neovim needs no extra configuration.
- Declarative install: `home.packages = with pkgs; [ nixd alejandra ];` in
  `~/.config/home-manager`.
- Stopgap install: `nix profile install nixpkgs#nixd nixpkgs#alejandra`. A later
  `home-manager switch` can drop these entries, so move them into `home.packages`.

## Home-manager configuration

- The flake is `~/.config/home-manager` (`flake.nix`, `home.nix`, `modules/`,
  assembled by `import-tree`).
- It does not evaluate right now (`nix flake show` fails inside `flake.nix`), so
  `home-manager switch` cannot add packages yet. Use `nix profile install` until
  it builds.
- `nixd` home-manager option completion (`programs.*`, `services.*`) needs a
  `homeConfigurations.<name>.options` output. `nix.lua` carries that expression
  commented out, with the condition that unlocks it.

## Poking at the Mason registry

`~/.local/share/nvim/mason/registries/github/mason-org/mason-registry/registry.json`
is a JSON **array** of package objects, not an object keyed by name:

```sh
jq -r '.[].name' registry.json        # correct
jq -r 'keys[]' registry.json          # yields nothing
```

## Verifying

`scripts/run-tests.sh` runs `tests/nix_spec.lua`: nixd attaches at the
`flake.nix` root, conform registers `alejandra`, the `nix` parser is installed.
Runtime checks skip when the binaries are missing.
