{
  self,
  lib,
  ...
}:
{
  perSystem =
    { pkgs, self', ... }:
    {
      packages.hyprlock-restore = pkgs.writeNuApplication {
        name = "hyprlock-restore";
        runtimeInputs = [
          pkgs.hyprland
          self'.packages.control
          self'.packages.hyprlock
        ];
        text = /* nu */ ''
          hyprctl --instance 0 'keyword misc:allow_session_lock_restore 1'
          ps | find hyprlock | get pid | each {|pid| kill --force $pid}
          control hyprlock
        '';
      };
    };

  flake.wrappers.hypridle =
    {
      config,
      wlib,
      pkgs,
      ...
    }:
    let
      turn-off-monitor = lib.escapeShellArg ''hl.dsp.dpms("on")'';
      turn-on-monitor = lib.escapeShellArg ''hl.dsp.dpms("off")'';
    in
    {
      imports = [ wlib.wrapperModules.hypridle ];

      options.runtimeInputs = lib.mkOption {
        type = lib.types.listOf lib.types.package;
        default = builtins.attrValues {
          inherit (pkgs) hyprland procps libnotify;
          inherit (self.packages.${pkgs.stdenv.hostPlatform.system}) control hyprlock;
        };
      };
      config = {
        prefixVar = [
          [
            "PATH"
            ":"
            "${lib.makeBinPath config.runtimeInputs}"
          ]
        ];
        settings = {
          general = {
            lock_cmd = "pidof hyprlock || hyprlock";
            before_sleep_cmd = "loginctl lock-session";
            after_sleep_cmd = "hyprctl dispatch ${turn-on-monitor}";
          };
          listener = [
            {
              timeout = 295;
              on-timeout = "notify-send 'Locking the session in 5 seconds'";
            }
            {
              timeout = 300;
              on-timeout = "pidof hyprlock || control hyprlock";
            }
            {
              timeout = 360;
              on-timeout = "hyprctl dispatch ${turn-off-monitor}";
              on-resume = "hyprctl dispatch ${turn-on-monitor}";
            }
          ];
        };

      };
    };

  flake.tree.nixos.gui.hypridle =
    {
      config,
      pkgs,
      self',
      ...
    }:
    {
      imports = [ self.wrappers.hypridle.install ];

      wrappers.hypridle = {
        enable = true;
        runtimeInputs = builtins.attrValues {
          inherit (pkgs) procps libnotify;
          inherit (self'.packages) control;
          hyprlock = config.wrappers.hyprlock.wrapper;
          hyprland = config.programs.hyprland.package;
        };
      };

      packages = lib.singleton self'.packages.hyprlock-restore;

      hj.systemd.services.hypridle = lib.fix (final: {
        enable = true;
        description = "Hypridle daemon";
        partOf = lib.singleton "graphical-session.target";
        after = final.partOf;
        wantedBy = final.partOf;
        unitConfig = {
          ConditionEnvironment = "WAYLAND_DISPLAY";
        };
        serviceConfig = {
          ExecStart = lib.getExe config.wrappers.hypridle.wrapper;
          Restart = "always";
          RestartSec = "10";
        };
      });
    };
}
