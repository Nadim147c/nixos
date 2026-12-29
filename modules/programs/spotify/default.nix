{ lib, ... }:
let
  appId = "com.spotify.Client";
in
{
  flake.tree.nixos.gui.spotify = {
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
        name = "spotify workspace 4";
        match.class = "^(spotify)$";
        workspace = "4 silent";
      };
    };
  };
}
