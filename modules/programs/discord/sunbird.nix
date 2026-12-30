{
  inputs,
  lib,
  ...
}:
{
  perSystem = { inputs', pkgs, ... }: {
    packages.discord = inputs.wrappers.lib.wrapPackage {
      inherit pkgs;
      package = inputs'.nixcord.packages.discord-phoenix.override {
        inherit (inputs'.nixcord.packages) sunbird;
      };
      prefixVar =
        let
          # NUKE for performance
          xdg-mime = pkgs.writeShellScriptBin "xdg-mime" ''
            if [[ "$1" == "query" && "$2" == "default" && "$3" == x-scheme-handler/discord-* ]]; then
              exit 0
            fi
            exec ${pkgs.xdg-utils}/bin/xdg-mime "$@"
          '';
        in
        lib.singleton [
          "PATH"
          ":"
          "${xdg-mime}/bin"
        ];
    };
  };

  flake.tree.nixos.gui.discord-phoenix =
    { self', ... }:
    {
      packages = lib.singleton self'.packages.discord;

      hj.programs.hyprland = {
        windowRules = lib.singleton {
          name = "discord workspace 3";
          match.class = "^([Dd]iscord|[Ee]quibop|vesktop|com.discord.libdiscord)$";
          workspace = "3 silent";
        };
        programs = lib.singleton {
          keys = [
            "SUPER"
            "D"
          ];
          autostart = true;
          exec = "${lib.getExe self'.packages.control} --memory=800M --cpu=180% ${lib.getExe self'.packages.discord}";
        };
      };

      programs.rong.settings.themes = lib.singleton {
        target = "discord-phoenix.css";
        links = "~/.local/share/discord-phoenix/sunbird/themes/rong.theme.css";
      };

      hj.xdg.config.files."rong/templates/discord-phoenix.css.tmpl".text = /* css */ ''
        /**
         * @name Rong
         * @description A theme made on ultracord.dev.
         * @version 1.0.0
         * @author rong
         */
        :root {
          --bg-tertiary: {{ .SurfaceContainer }};
          --bg-secondary: {{ .Background }};
          --bg-primary: {{ .Surface }};
          --bg-elevated: {{ .SurfaceContainerHigh }};
          --accent-color: {{ .Primary }};
          --text-normal: {{ .OnBackground }};
          --text-muted: {{ .OnSurfaceVariant }};
          --ui-border-color: {{ .OutlineVariant }};
          --header-primary: {{ .Primary }};
          --mention-foreground: {{ .PrimaryFixed }};
          --button-filled-brand-background: {{ .Secondary }};
          --button-filled-brand-text: {{ .OnSecondary}};
          --radius-scale: 0;
        }
      '';
    };
}
