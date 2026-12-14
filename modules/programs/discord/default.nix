{
  config,
  self,
  lib,
  ...
}:
let
  inherit (lib.meta) getExe;
  inherit (lib.strings) escapeShellArg;
  inherit (lib.lists) singleton;
  inherit (config) username;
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
            "!xdg-data"
            "!xdg-download"
            "!xdg-music"
            "!xdg-pictures"
            "!xdg-videos"
            "${config.hj.directory}/.portal"
            "${config.hj.xdg.config.directory}/equibop"
            "xdg-config/equibop"
            # keep-sorted end
          ];
          Environment.EQUICORD_USER_DATA_DIR = "${config.hj.xdg.config.directory}/equibop";
        };
      };

      systemd.tmpfiles.rules = [
        "d ${config.hj.xdg.config.directory}/equibop 0755 ${username} users -"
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

      programs.rong.settings.themes = singleton {
        target = "discord.css";
        links = "~/.config/equibop/settings/quickCss.css";
      };

      system.userActivationScripts.updateEquibopSettings = {
        text = /* bash */ ''
          target="$HOME/.config/equibop/settings/settings.json"
          override=${./settings.json}

          if [ -f "$target" ]; then
            ${pkgs.coreutils}/bin/cp -f "$target" "$target.bak"
            tmp=$(${pkgs.coreutils}/bin/mktemp)
            ${pkgs.jq}/bin/jq -s '.[0] * .[1]' "$target" "$override" > "$tmp"
            ${pkgs.coreutils}/bin/mv -f "$tmp" "$target"
          else
            ${pkgs.coreutils}/bin/mkdir -p "$(${pkgs.coreutils}/bin/dirname "$target")"
            ${pkgs.coreutils}/bin/cp -f "$override" "$target"
          fi
        '';
      };

      hj.xdg.mime-apps =
        lib.x.genMimes
          [ "${appId}.desktop" "discord.desktop" ]
          [ "x-scheme-handler/discord" ];
    };
}
