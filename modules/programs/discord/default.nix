{ self, lib, ... }:
let
  inherit (lib.meta) getExe;
  inherit (lib.strings) escapeShellArg;
  inherit (lib.lists) singleton;
  appId = "org.equicord.equibop";
in
{
  flake.tree.nixos.gui.discord =
    {
      config,
      pkgs,
      system,
      ...
    }:
    let
      inherit (self.packages.${system}) control;
    in
    {
      services.flatpak = {
        packages = singleton appId;
        overrides.settings."${appId}" = {
          Context.filesystems = [
            # keep-sorted start
            "!xdg-config"
            "!xdg-data"
            "!xdg-download"
            "!xdg-music"
            "!xdg-pictures"
            "!xdg-videos"
            "${config.hj.directory}/.portal"
            "xdg-config/equibop"
            # keep-sorted end
          ];
        };
      };

      systemd.tmpfiles.rules = [
        "L+ /run/user/1000/discord-ipc-0 - - - - .flatpak/${appId}/xdg-run/discord-ipc-0"
      ];

      hj.programs.hyprland = {
        windowRules = singleton {
          name = "discord workspace 3";
          match.class = "^([Dd]iscord|[Ee]quibop|vesktop)$";
          workspace = "3 silent";
        };
        programs = singleton {
          keys = [
            "SUPER"
            "D"
          ];
          autostart = true;
          exec = "${getExe control} --memory=800M --cpu=80% -- flatpak run ${escapeShellArg appId}";
        };
      };

      hj.xdg.config.files."rong/templates/discord.css.tmpl".source = pkgs.replaceVars ./theme.css {
        font = "Pixelify Sans";
        code-font = "JetBrainsMono Nerd Font";
        colors = "off";
      };

      # programs.rong.settings.themes = singleton {
      #   target = "discord.css";
      #   links = "~/.config/Equicord/settings/quickCss.css";
      # };

      hj.xdg.mime-apps =
        lib.x.genMimes
          [
            "${appId}.desktop"
            "discord.desktop"
          ]
          [ "x-scheme-handler/discord" ];
    };
}
