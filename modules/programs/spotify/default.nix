{ lib, ... }:
let
  appId = "com.spotify.Client";
in
{
  flake.tree.nixos.gui.spotify = { self', ... }: {
    services.flatpak = {
      packages = lib.singleton appId;
      overrides.settings."${appId}" = {
        Context.filesystems = [
          # keep-sorted start
          "!xdg-data"
          "!xdg-download"
          "!xdg-music"
          "!xdg-pictures"
          "!xdg-videos"
          # keep-sorted end
        ];
      };
    };

    hj.programs.hyprland = {
      windowRules = lib.singleton {
        name = "music player workspace 4";
        match.class = "^(spotify)$";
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
  };
}
