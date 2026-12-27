{ lib, ... }:
{
  flake.tree.nixos.gui.helium =
    {
      inputs',
      self',
      ...
    }:
    {
      programs.chromium.policiesDirs = lib.singleton "chromium/policies";

      packages = lib.singleton inputs'.helium.packages.default;

      hj.programs.hyprland.programs = lib.singleton {
        keys = [
          "SUPER"
          "B"
        ];
        autostart = true;
        exec = "${lib.getExe self'.packages.control} --memory=2G --cpu=300%  ${lib.getExe inputs'.helium.packages.default}";
      };

      hj.xdg.mime-apps = lib.x.genMimes "helium.desktop" [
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
