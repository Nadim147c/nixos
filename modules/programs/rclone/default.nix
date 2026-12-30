{
  inputs,
  lib,
  ...
}@flakeArgs:
let
  inherit (flakeArgs.config) username;
in
{
  flake.tree.nixos.base.rclone =
    { config, ... }:
    let
      inherit (config.sops) secrets;
    in
    {
      imports = [ inputs.rclone-nix.nixosModules.default ];

      systemd.services.rclone-mount-gdrive.serviceConfig = {
        ProtectHome = lib.mkForce false;
      };

      services.rclone-nix = {
        enable = true;
        user = username;
        group = "users";

        mounts.gdrive = {
          remote = "gdrive-enc:gdrive";
          mountPoint = "${config.hj.directory}/gdrive";

          settings = {
            gdrive = {
              type = "drive";
              scope = "drive";
              config_is_local = "true";
              disable_http2 = "true";
              client_idFile = secrets."rclone/gdrive/id".path;
              client_secretFile = secrets."rclone/gdrive/secret".path;
            };
            gdrive-enc = {
              type = "crypt";
              remote = "gdrive:encrypted";
              directory_name_encryption = "true";
              filename_encryption = "standard";
              passwordFile = secrets."rclone/crypt/pass".path;
              password2File = secrets."rclone/crypt/salt".path;
            };
          };

          extraFlags = {
            allow-non-empty = true;
            allow-other = true;
            buffer-size = "256M";
            vfs-cache-mode = "full";
            vfs-read-chunk-size = "128M";
            vfs-read-chunk-size-limit = "1G";
            dir-cache-time = "5000h";
            poll-interval = "15s";
            vfs-cache-max-age = "1h";
            vfs-cache-max-size = "1G";
            umask = "000";
            gid = "100";
          };
        };
      };
    };
}
