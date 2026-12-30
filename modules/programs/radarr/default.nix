{
  lib,
  ...
}@flakeArgs:
let
  inherit (flakeArgs.config) username;
in
{
  flake.tree.nixos.server.radarr =
    { config, pkgs, ... }:
    {
      packages = [
        (pkgs.makeIcons "radarr" "${config.services.radarr.package}/lib/radarr/UI/Content/Images/Icons/favicon.ico")
        (pkgs.makeDesktopItem {
          name = "radarr-web";
          desktopName = "Radarr";
          genericName = "Movie Manager";
          exec = "${lib.getExe' pkgs.xdg-utils "xdg-open"} http://127.0.0.1:${toString config.services.radarr.settings.server.port}";
          terminal = false;
          categories = [ "Network" ];
          icon = "radarr";
          type = "Application";
        })
      ];

      # one bind mount for downloads and library, so imports can hardlink
      systemd.services.radarr.serviceConfig = {
        ProtectHome = lib.mkForce "tmpfs";
        BindPaths = lib.singleton config.xdg-dirs.torrents; # read-write
      };

      systemd.tmpfiles.rules = lib.singleton "d ${config.xdg-dirs.torrents}/movies 0755 ${username} users - -";

      services.radarr = {
        enable = true;
        user = username;
        group = "users";
        environmentFiles = lib.singleton config.sops.secrets.arr.path;
        # no login screen; the firewall limits access to the LAN
        settings.auth.method = "External";
      };
    };
}
