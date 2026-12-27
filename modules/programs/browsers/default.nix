{ lib, ... }:

{
  flake.tree.nixos.gui.chromium = { config, pkgs, ... }: {
    programs.chromium.policiesDirs = lib.singleton "chromium/policies";

    hj.programs.hyprland.windowRules = lib.singleton {
      name = "browser workspace 2";
      match.class = "^(brave(-origin)|zen-(beta|browser)|[hH]elium)$";
      workspace = "2 silent";
    };

    programs.rong.settings.themes = lib.singleton {
      target = "chromium.json";
      installs = "/tmp/chromium.json";
    };

    systemd.services.chromium-update-theme = {
      description = "Update Chromium managed policy theme color";
      serviceConfig = {
        Type = "oneshot";
        ExecStart = pkgs.writers.writeNu "chromium-update-theme" /* nu */ ''
          def main [] {
            let input_path = "/tmp/chromium.json"

            let theme = open $input_path

            let color = $theme.BrowserThemeColor? | default ""
            if not ($color =~ "^#[0-9a-fA-F]{6}$") {
              print --stderr "BrowserThemeColor key is missor or not a valid color from input JSON."
              exit 1
            }

            ${lib.concatMapStringsSep "\n" (dir: /* nu */ ''
              {BrowserThemeColor: $color} | save --force "/etc/${dir}/managed/colors.json"
            '') config.programs.chromium.policiesDirs}
          }
        '';

      };
    };

    systemd.paths.chromium-update-theme = {
      description = "Monitor /tmp/chromium.json for Chromium theme changes";
      wantedBy = lib.singleton "multi-user.target";
      pathConfig = {
        PathChanged = "/tmp/chromium.json";
        Unit = "chromium-update-theme.service";
      };
    };
  };
}
