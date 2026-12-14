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
          exec = "${lib.getExe self'.packages.control} ${lib.getExe config.hj.programs.nixcord.finalPackage.phoenix}";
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
              makeEnabledAttrs [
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
              ]
              // {
                fakenitro = {
                  renderOwnMessages = true;
                };
              };
          };
        };
      };

    };
}
