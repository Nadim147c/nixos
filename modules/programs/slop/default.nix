{ self, lib, ... }:
let
  inherit (lib.x) opt;

  perms = rec {
    makePermission = perm: args: map (arg: "${perm}(${arg})") (lib.toList args);
    readFile = makePermission "read_file";
    writeFile = makePermission "write_file";
    command = makePermission "command";
  };

  settings = {
    "$schema" = "https://antigravity.google/schemas/v1/settings.json";

    altScreenMode = "always";
    pickerGrouping = "grouped";

    verbosity = "high";
    useTerminalCursor = true;

    permissions.allow =
      perms.readFile [
        "/nix/store"
        "/run/current-system/sw"
        "/etc"
      ]
      ++ perms.command [
        "git log"
        "git diff"
      ];

    permissions.deny = perms.command [
      "find"
      "grep"
    ];

    historySize = -1; # Keep it all.

    showFeedbackSurvey = false;
    showTips = false;
    useG1Credits = false;
  };
in
{
  flake.wrappers.antigravity-cli =
    {
      config,
      pkgs,
      wlib,
      ...
    }:
    {
      imports = [ wlib.modules.default ];
      options = {
        prompt = opt.block ''
          Use modern CLI tools instead of legacy equivalents:
          - Use `rg` instead of `grep` for searching file contents.
          - Use `fd` instead of `find` for finding files and directories.
          - Use `jq/yq` instead of `python -m json.tool` for inspecting or transforming JSON.
          - Use `jj` instead of `git` for version control operations.
          - Use `iets nix fmt` when available.
        '';
        settings = opt.attrs.recursive settings;
        skills = opt.attrs.any {
          jj-fix-conflicts = pkgs.fetchurl {
            url = "https://raw.githubusercontent.com/RediSearch/RediSearch/1b16e9bbfdc182a99c0f97daca2782df0fdd8db7/.skills/jj-fix-conflicts/SKILL.md";
            hash = "sha256-3phPZOxFlRp91gMpwD/X8TmTCDZAW35wyKU+kQIiYm4=";
          };
          jj-workspace = pkgs.fetchurl {
            url = "https://raw.githubusercontent.com/RediSearch/RediSearch/1b16e9bbfdc182a99c0f97daca2782df0fdd8db7/.skills/jj-workspace/SKILL.md";
            hash = "sha256-kp6ztmpMjrGNxP0gPQ5Nh9D4aWmZturNmGxzLO4X11Q=";
          };
          jj-split-changeset = pkgs.fetchurl {
            url = "https://raw.githubusercontent.com/RediSearch/RediSearch/1b16e9bbfdc182a99c0f97daca2782df0fdd8db7/.skills/jj-split-changeset/SKILL.md";
            hash = "sha256-ZMq0FmOcuR3XgIQiORvF0VDoNqu3APgdLqvuyhEQ1ks=";
          };
        };
        paths = opt.list.pkg (
          with pkgs;
          [
            yq
            jq
            ripgrep
            fd
            coreutils-full
          ]
        );
      };
      config = {
        package = lib.mkDefault pkgs.unstable.antigravity-cli;
        runShell = lib.singleton /* bash */ ''
          export XDG_CONFIG_HOME="''${XDG_CONFIG_HOME:-$HOME/.config}"
          export ANTIGRAVITY_GEMINI_DIR="$HOME/.gemini"
          export ANTIGRAVITY_APP_DATA_DIR="$ANTIGRAVITY_GEMINI_DIR/antigravity-cli"
          mkdir -p "$ANTIGRAVITY_APP_DATA_DIR"
          export AGY_CLI_DISABLE_AUTO_UPDATE="true"

          install -Dm644 ${lib.escapeShellArg config.constructFiles.geminiMd.path} "$ANTIGRAVITY_GEMINI_DIR/GEMINI.md"

          target_config="$ANTIGRAVITY_APP_DATA_DIR/settings.json"
          nix_config=${lib.escapeShellArg config.constructFiles.settings.path}
          tmp_config="$(mktemp "$ANTIGRAVITY_APP_DATA_DIR/.settings.json.XXXXXX")"

          if [ -s "$target_config" ]; then
            existing_config="$target_config"
          else
            existing_config="{}"
          fi

          resolved_gomodcache="''${GOMODCACHE:-}"
          if [ -z "$resolved_gomodcache" ] && command -v go >/dev/null 2>&1; then
            resolved_gomodcache="$(go env GOMODCACHE 2>/dev/null || true)"
          fi

          ${lib.getExe pkgs.jq} -n \
            --arg gomodcache "$resolved_gomodcache" \
            --slurpfile base <(if [ "$existing_config" = "{}" ]; then printf '{}\n'; else cat "$existing_config"; fi) \
            --slurpfile overlay "$nix_config" '
            def deep_merge(a; b):
              if (a | type) == "object" and (b | type) == "object" then
                reduce ((a | keys_unsorted) + (b | keys_unsorted) | unique[]) as $k (
                  {};
                  .[$k] = deep_merge(a[$k]; b[$k])
                )
              elif (a | type) == "array" and (b | type) == "array" then
                (a + b) | unique
              elif b != null then
                b
              else
                a
              end;
            def add_gomodcache:
              if $gomodcache != "" then
                .permissions //= {}
                | .permissions.allow = (((.permissions.allow // []) + ["read_file(\($gomodcache))"]) | unique)
              else
                .
              end;
            deep_merge($base[0]; $overlay[0]) | add_gomodcache
          ' > "$tmp_config"

          mv -f "$tmp_config" "$target_config"

          ${lib.concatMapAttrsStringSep "" (name: path: ''
            install -Dm644 ${path} "$ANTIGRAVITY_GEMINI_DIR/config/skills/${name}.md"
          '') config.skills}
        '';
        prefixVar = lib.singleton [
          "PATH"
          ":"
          (lib.makeBinPath config.paths)
        ];
        constructFiles = {
          settings = {
            relPath = "antigravity-cli-settings.json";
            content = builtins.toJSON config.settings;
          };
          geminiMd = {
            relPath = "GEMINI.md";
            content = config.prompt;
          };
        };
      };
    };

  flake.tree.nixos.dev.slop =
    { config, ... }:
    {
      imports = [ self.wrappers.antigravity-cli.install ];
      wrappers.antigravity-cli = {
        enable = true;
        settings = lib.recursiveUpdate settings {
          permissions.allow =
            settings.permissions.allow
            ++ lib.optionals (config.environment.sessionVariables ? GOMODCACHE) (
              let
                raw = config.environment.sessionVariables.GOMODCACHE;
              in
              lib.optionals (lib.hasPrefix "/" raw) (perms.readFile raw)
            );
        };
      };
    };
}
