{ lib, ... }@flakeArgs:
let
  inherit (flakeArgs.config) username;
in
{
  flake.tree.nixos.server.sonarr =
    { config, pkgs, ... }:
    {
      packages = [
        (pkgs.makeIcons "sonarr" "${config.services.sonarr.package}/lib/sonarr/bin/UI/Content/Images/Icons/favicon.ico")
        (pkgs.makeDesktopItem {
          name = "sonarr-web";
          desktopName = "Sonarr";
          genericName = "TV Show Manager";
          exec = "${lib.getExe' pkgs.xdg-utils "xdg-open"} http://127.0.0.1:${toString config.services.sonarr.settings.server.port}";
          terminal = false;
          categories = [ "Network" ];
          icon = "sonarr";
          type = "Application";
        })
      ];

      # one bind mount for downloads and library, so imports can hardlink
      systemd.services.sonarr.serviceConfig = {
        ProtectHome = lib.mkForce "tmpfs";
        BindPaths = lib.singleton config.xdg-dirs.torrents; # read-write
      };

      systemd.tmpfiles.rules = lib.singleton "d ${config.xdg-dirs.torrents}/tv 0755 ${username} users - -";

      services.sonarr = {
        enable = true;
        user = username;
        group = "users";
        environmentFiles = lib.singleton config.sops.secrets.arr.path;
        # no login screen; the firewall limits access to the LAN
        settings.auth.method = "External";
      };
    };
}
