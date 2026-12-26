{ lib, ... }:
{
  flake.tree.nixos.server.prowlarr =
    { config, pkgs, ... }:
    {
      packages = [
        (pkgs.makeIcons "prowlarr" "${config.services.prowlarr.package}/lib/prowlarr/UI/Content/Images/Icons/favicon.ico")
        (pkgs.makeDesktopItem {
          name = "prowlarr-web";
          desktopName = "Prowlarr";
          genericName = "Indexer Manager";
          exec = "${lib.getExe' pkgs.xdg-utils "xdg-open"} http://127.0.0.1:${toString config.services.prowlarr.settings.server.port}";
          terminal = false;
          categories = [ "Network" ];
          icon = "prowlarr";
          type = "Application";
        })
      ];

      services.prowlarr = {
        enable = true;
        environmentFiles = lib.singleton config.sops.secrets.arr.path;
        # no login screen; the firewall limits access to the LAN
        settings.auth.method = "External";
      };

      services.flaresolverr = {
        enable = true;
        port = 8191;
        package = pkgs.unstable.flaresolverr;
        openFirewall = true;
      };
      systemd.services.flaresolverr.serviceConfig = {
        CPUQuota = "120%";
        MemoryHigh = "850M";
        MemoryMax = "1G";
      };
    };
}
