# Shared glue: firewall and the first-run wiring between the apps.
{ config, lib, ... }:
let
  inherit (config) username;

  indexers = [ ];

  apps = [
    "sonarr"
    "radarr"
    "prowlarr"
  ];
in
{
  flake.tree.nixos.server.arr =
    { config, pkgs, ... }:
    let
      url = app: "http://127.0.0.1:${toString config.services.${app}.settings.server.port}";
      library = config.xdg-dirs.torrents;

      setupConfig = pkgs.writers.writeJSON "arr-setup.json" {
        inherit indexers;
        sonarr = {
          url = url "sonarr";
          rootFolder = "${library}/tv";
        };
        radarr = {
          url = url "radarr";
          rootFolder = "${library}/movies";
        };
        prowlarr.url = url "prowlarr";
        flaresolverrUrl = "http://127.0.0.1:${toString config.services.flaresolverr.port}";
        qbittorrentPort = config.services.qbittorrent.webuiPort;
      };

      services = map (app: "${app}.service") apps;
    in
    {
      systemd.tmpfiles.rules = lib.singleton "d ${library} 0755 ${username} users - -";

      systemd.services.arr-setup = {
        description = "Wire Sonarr, Radarr, Prowlarr and qBittorrent together";
        wantedBy = lib.singleton "multi-user.target";
        requires = services;
        wants = lib.singleton "qbittorrent.service";
        after = services ++ [ "qbittorrent.service" ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          DynamicUser = true;
          EnvironmentFile = config.sops.secrets.arr.path;
          ExecStart = "${lib.getExe pkgs.python3} ${./arr-setup.py} ${setupConfig}";
          Restart = "on-failure";
          RestartSec = 30;
        };
      };
    };
}
