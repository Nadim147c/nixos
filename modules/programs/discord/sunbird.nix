{
  inputs,
  lib,
  ...
}:
{
  perSystem = { inputs', ... }: {
    packages.discord = inputs'.nixcord.packages.discord-phoenix.override {
      inherit (inputs'.nixcord.packages) sunbird;
    };
  };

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
          exec = "${lib.getExe self'.packages.control} --memory=800M --cpu=180% ${lib.getExe config.hj.programs.nixcord.finalPackage.phoenix}";
        };
      };

      hj.programs.nixcord = {
        enable = true;
        discord.electron.enable = false;
        discord.phoenix = {
          enable = true;
          clientMod = "sunbird";
        };
        config.plugins.sunbird =
          lib.recursiveUpdate
            (makeEnabledAttrs [
              # keep-sorted start remove_duplicates=yes
              "always-expand-roles"
              "bigger-stream-preview"
              "blur-nsfw"
              "call-timer"
              "clear-urls"
              "collapse-channels"
              "desktop-themes"
              "emoji-spam"
              "fakenitro"
              "fix-embeds"
              "font-changer"
              "game-activity-toggle"
              "gif-paste"
              "gif-provider-switcher"
              "global-badges"
              "hide-composer-buttons"
              "member-count"
              "more-quick-reactions"
              "native-titlebar"
              "new-guild-settings"
              "no-ads"
              "no-reply-mention"
              "no-telemetry"
              "platform-indicators"
              "quick-delete"
              "read-all"
              "relationship-notifier"
              "server-details"
              "silent-typing"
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
