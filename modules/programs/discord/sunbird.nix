{
  inputs,
  lib,
  ...
}:
{
  flake.tree.nixos.gui.discord-phoenix =
    { config, self', ... }:
    let
      makeEnabledAttrs = list: lib.genAttrs list (lib.const { enable = true; });
    in
    {
      hjem.extraModules = [ inputs.nixcord.hjemModules.nixcord ];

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
          exec = "${lib.getExe self'.packages.control} --memory=800M --cpu=80% ${lib.getExe config.hj.programs.nixcord.finalPackage.phoenix}";
        };
      };

      hj.programs.nixcord = {
        enable = true;
        discord.enable = false;
        discord.phoenix = {
          enable = true;
          sunbird = {
            enable = true;
            config.plugins =
              lib.recursiveUpdate
                (makeEnabledAttrs [
                  # keep-sorted start
                  "always-expand-roles"
                  "bigger-stream-preview"
                  "blur-nsfw"
                  "call-timer"
                  "clear-urls"
                  "collapse-channels"
                  "emoji-spam"
                  "fakenitro"
                  "favorite-anything"
                  "fix-embeds"
                  "font-changer"
                  "game-activity-toggle"
                  "gif-paste"
                  "member-count"
                  "more-quick-reactions"
                  "native-titlebar"
                  "no-ads"
                  "no-reply-mention"
                  "no-telemetry"
                  "platform-indicators"
                  "quick-delete"
                  "read-all"
                  "relationship-notifier"
                  "silent-typing"
                  "spoiler-mode"
                  "spotify-tweaks"
                  "valid-user"
                  # keep-sorted end
                ])
                {
                  fakenitro = {
                    renderOwnMessages = true;
                  };
                };
          };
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
