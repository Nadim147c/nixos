{
  config,
  lib,
  ...
}:

{
  flake.tree.nixos.gui.sonora =
    {
      pkgs,
      self',
      system,
      ...
    }:
    let
      inherit (config.flake.flatpak.apps.sonora.${system}) url sha256;
      appId = "io.github.nolight132.sonora";
    in
    {
      hj.programs.hyprland = {
        windowRules = lib.singleton {
          name = "sonora workspace 4";
          match.class = "^(io.github.nolight132.)?(sonora)$";
          workspace = "4 silent";
        };
        programs = lib.singleton {
          keys = [
            "SUPER"
            "M"
          ];
          autostart = true;
          exec = "${lib.getExe self'.packages.control} flatpak run -- ${lib.escapeShellArg appId}";
        };
      };

      hj.xdg.config.files."rong/templates/sonora.json.tmpl".source = ./sonora-theme.json;

      programs.rong.settings.themes = lib.singleton {
        target = "sonora.json";
        links = "~/.config/sonora/themes/rong.json";
      };

      services.flatpak = {
        packages = lib.singleton {
          inherit appId sha256;
          bundle = toString <| pkgs.fetchurl { inherit url sha256; };
        };
        overrides.settings."${appId}" = {
          Context.filesystems = [
            "xdg-config/sonora"
            "xdg-music"
          ];
        };
      };

      hj.xdg.mime-apps = lib.x.genMimes "io.github.nolight132.sonora.desktop" [
        "x-scheme-handler/spotify"
      ];
    };
}
