# Repository Guidelines

NixOS flake configuration structured with `flake-parts`, `import-tree`, Hjem, and `nix-wrapper-modules`.

## Tooling & Commands

Use modern CLI tools instead of legacy equivalents:
- `rg` instead of `grep` for searching file contents.
- `fd` instead of `find` for finding files and directories.
- `jq` / `yq` instead of `python -m json.tool` for JSON/YAML.
- `jj` instead of `git` for version control.
- `iets nix fmt` (or `just fmt`) for formatting and linting.

Common tasks (see `justfile`):
- `iets nix fmt` / `just fmt` — run treefmt (`nixfmt`, `nib`, `gofumpt`, `shellcheck`, `shfmt`, `just`, `qmlformat`, `stylua`, `taplo`, `keep-sorted`, `actionlint`, `topiary-nushell`).
- `just check` — `nix flake check`.
- `just build` — `nh os build --accept-flake-config . --keep-going`.
- `just switch` / `just boot` / `just fast-switch` — activate or stage the system configuration.
- `just update-flatpak` — update Flatpak config via `nu ./modules/features/flatpak/update.nu`.
- `just quickshell-dev` — compile `*.frag` shaders with `qsb` and run Quickshell dev mode.

## Repository Layout

- `flake.nix` — inputs (sorted with `keep-sorted`) and `flake-parts` entry point using `inputs.import-tree ./modules`. `lib` is extended with `lib.x` from `./lib`.
- `lib/` — custom helpers exposed under `lib.x`:
  - `lib/default.nix` — `generateConfig`, `genMimes`, `cut`, numeric/string helpers.
  - `lib/options.nix` — typed option constructors under `lib.x.opt` (`bool`, `int`, `num`, `line`, `str`, `block`, `path`, `pkg`, `recursive`, plus `opt.null.*`, `opt.attrs.*`, `opt.list.*`, and `opt.createOption`).
  - `lib/generators/` — custom config generators.
- `modules/` — auto-imported by `import-tree`; every `.nix` file under `modules/` is evaluated as a flake-parts module:
  - `modules/hosts/<host>/` — host configs registered via `configurations.nixos.<host>.module` using `lib.x.generateConfig config.flake.tree.nixos { ... }`.
  - `modules/features/` — system-wide features.
  - `modules/programs/` — per-program modules (and `config.flake.modules.neovim` for `nvf`).
  - `modules/dev/` — language/development tooling modules.
  - `modules/scripts/` — custom scripts registered via `options.scripts.<name>` (`name`, `cond`, `completion`, `script`); `modules/scripts.nix` wires them into packages, Carapace specs, and `yajsv` completion schema checks.
  - `modules/nixpkgs.nix` — auto-loads `overlays/*/default.nix` and `pkgs/*/default.nix`, and maintains the sorted `allowUnfreePredicate` list.
  - `modules/meta.nix` — read-only `username`, `fullname`, and `email` options.
  - `modules/systems.nix` — `x86_64-linux` and `aarch64-linux`, plus `self'`/`inputs'` in NixOS modules.
  - `modules/treefmt.nix` — formatter and `nib` linter configuration (`vendor/*` excluded).
- `overlays/<name>/default.nix` — auto-loaded overlays taking `inputs: final: prev: { ... }` (use `_: _: prev:` when unused). `pkgs.unstable` comes from `overlays/unstable`.
- `pkgs/<name>/default.nix` — auto-exposed as `perSystem.packages.<name>` via `pkgs.callPackage`.
- `secrets/secrets.yaml` — SOPS-managed secrets.

## Module & Code Conventions

- **Module tree**: Define NixOS modules under `flake.tree.nixos.<category>.<name>`. Existing categories are `base`, `dev`, `game`, `gui`, `hack`, `network`, `server`, and `wireless`. Shared plumbing belongs in `flake.tree.nixos.base.common`.
- **User configuration**: Use Hjem options (`hj.files`, `hj.xdg.config.files`, `hj.xdg.data.files`, `hj.xdg.mime-apps`, `hj.programs.hyprland`, `hj.directory`).
- **Package wrapping**: Prefer `inputs.wrappers.lib.wrapPackage` (or `flake.wrappers.<name>` via `nix-wrapper-modules`).
- **Options**: Prefer `lib.x.opt.*` helpers over raw `mkOption` where they fit.
- **Nix syntax**:
  - `pipe-operators` (`|>` and `<|`) are enabled and used across `lib/`, `modules/`, and `overlays/`.
  - Prefer `inherit` (e.g., `inherit (prev) config;`) and `lib.singleton` for single-element lists.
  - Use `lib.getExe` for executables.
  - Annotate multiline embedded code strings with language comments: `/* bash */ ''`, `/* fish */ ''`, `/* nu */ ''`, `/* css */ ''`, `/* javascript */ ''`.
- **Keep `nib` clean** (enforced by `treefmt`):
  - Remove unused `inherit` bindings.
  - Prefix unused function arguments with `_` (e.g., `_final`).
  - Omit unnecessary parentheses around `assert` conditions (`assert isFloat f;`).
  - Avoid shadowing flake-level `config` inside nested modules (use `@flakeArgs` if both are needed).
- **Sorting**: Preserve and respect `keep-sorted` block markers (using `#` in Nix and `//` in QML); use `block=yes` on multiline attrset blocks like `flake.nix` inputs.
- **Formatting**: Run `iets nix fmt` after changes.

## Commit Style (`jj`)

Use concise, lowercase, imperative messages scoped by path without a trailing period:
- `programs/<name>: <summary>` (e.g., `programs/sonora: handle spotify uri scheme`)
- `scripts/<name>: <summary>`
- `overlays/<name>: <summary>`
- `flake: <summary>`
- `treewide: <summary>`
- `ci: <summary>` / `github/workflows/<name>: <summary>`
