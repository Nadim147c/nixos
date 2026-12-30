{
  inputs,
  lib,
  ...
}@flakeArgs:
let
  inherit (flakeArgs.config) username;
in
{
  flake.tree.nixos.server.jellyfin =
    { config, pkgs, ... }:
    {
      packages = [
        (
          pkgs.makeIcons "jellyfin"
          <| pkgs.fetchurl {
            url = "https://raw.githubusercontent.com/jellyfin/jellyfin-ux/69a2b7b1237732a134dd501ff55b9404cf2d1601/logos/PNG-4x/jellyfin-icon--color-on-light.png";
            hash = "sha256-RL8lhSq1Y/bBRlIQRVjBXWCFRQjjy/EbGCZEKrvCK70=";
          }
        )
        (pkgs.makeDesktopItem {
          name = "jellyfin-web";
          desktopName = "Jellyfin";
          genericName = "Media Server";
          exec = "${lib.getExe' pkgs.xdg-utils "xdg-open"} http://127.0.0.1:8096";
          terminal = false;
          categories = [
            "AudioVideo"
            "Network"
          ];
          icon = "jellyfin";
          type = "Application";
        })
      ];

      systemd.services.jellyfin.serviceConfig = {
        ProtectHome = lib.mkForce "tmpfs";
        BindReadOnlyPaths = lib.singleton config.xdg-dirs.torrents;
      };

      services.jellyfin = {
        enable = true;
        user = username;
        group = "users";
        openFirewall = true;
      };
    };

  flake.tree.nixos.gui.jellyfin =
    { pkgs, ... }:
    {
      packages =
        lib.singleton
        <| inputs.wrappers.lib.wrapPackage {
          inherit pkgs;
          package = pkgs.jellyfin-media-player;
          addFlag = [
            "--platform"
            "xcb"
          ];
        };
    };
}
