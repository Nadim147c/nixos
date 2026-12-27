{ lib, ... }:
{
  flake.tree.nixos.gui.brave = { pkgs, self', ... }: {
    programs.chromium.policiesDirs = lib.singleton "brave/policies";

    packages = lib.singleton pkgs.brave-origin;

    hj.programs.hyprland.programs = lib.singleton {
      keys = [
        "SUPER"
        "B"
      ];
      autostart = true;
      exec = "${lib.getExe self'.packages.control} --memory=2G --cpu=300% ${lib.getExe pkgs.brave-origin}";
    };

    hj.xdg.mime-apps = lib.x.genMimes "brave.desktop" [
      # Web Pages & Documents
      "text/html"
      "text/xml"
      "application/xhtml+xml"
      "application/xml"
      "application/json"
      "application/pdf"
      # Plain Text
      "text/plain"
      # URI Schemes (Protocols handled by browsers)
      "x-scheme-handler/http"
      "x-scheme-handler/https"
      "x-scheme-handler/about"
      "x-scheme-handler/unknown"
    ];
  };
}
