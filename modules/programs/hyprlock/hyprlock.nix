{
  lib,
  self,
  ...
}@flakeArgs:

let
  fancy = "Electroharmonix";
  main = "Roboto Flex";
  fallback = "Noto Font";

  settings = {
    background = {
      monitor = "";
      path = "$image";
      color = "$background";
      blur_passes = 2;
      contrast = 1.0;
      brightness = 0.5;
      vibrancy = 0.2;
      vibrancy_darkness = 0.2;
    };

    general = {
      hide_cursor = false;
    };

    input-field = {
      monitor = "";
      size = "250,60";
      outline_thickness = 2;
      dots_size = 0.2;
      dots_spacing = 0.35;
      dots_center = true;
      outer_color = "$outline";
      inner_color = "$background";
      font_color = "$on_background";
      fade_on_empty = false;
      fail_color = "$error";
      check_color = "$primary";
      rounding = -1;
      placeholder_text = ''<i><span foreground="$primary_hex">Password</span></i>'';
      hide_input = false;
      position = "0, -70";
      halign = "center";
      valign = "center";
    };

    label = [
      # Time label
      {
        monitor = "";
        text = "cmd[update:1000] date +\"%-I:%M%p\"";
        color = "$on_background";
        font_size = 95;
        font_family = "${fancy}, ${fallback}";
        position = "0, 120";
        halign = "center";
        valign = "center";
      }

      # Date label
      {
        monitor = "";
        text = "cmd[update:1000] date +\"%A, %B %d\"";
        color = "$primary";
        font_size = 16;
        font_family = "${main}, ${fallback}";
        position = "0, 50";
        halign = "center";
        valign = "center";
      }

      # Greeting label
      {
        monitor = "";
        text = "Hi, ${flakeArgs.config.fullname}";
        color = "$on_background";
        font_size = 14;
        font_family = "${main}, ${fallback}";
        position = "0, -10";
        halign = "center";
        valign = "center";
      }
    ];
  };
in
{

  flake.wrappers.hyprlock =
    { wlib, pkgs, ... }:
    {
      imports = [ wlib.wrapperModules.hyprlock ];
      importantPrefixes = [
        "$"
        "bezier"
        "monitor"
        "size"
        "source"
      ];
      settings = settings // {
        source = pkgs.replaceVars ./hyprlock.conf {
          image = ./../../../wallpaper.png;
        };
      };
    };

  flake.tree.nixos.gui.hyprlock =
    {
      config,
      pkgs,
      system,
      ...
    }:
    {
      imports = [ self.wrappers.hyprlock.install ];
      wrappers.hyprlock = {
        enable = true;
        settings = settings // {
          source = lib.mkForce "${config.hj.xdg.state.directory}/rong/hyprland.conf";
        };
      };

      security.pam.services.hyprlock.enable = true;
      hj.packages = builtins.attrValues {
        inherit (self.packages.${system}) electroharmonix;
        inherit (pkgs) roboto-flex;
        inherit (pkgs.nerd-fonts) jetbrains-mono;
      };
    };
}
