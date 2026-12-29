{
  flake.tree.nixos.base.nix = {
    nix.settings = {
      eval-cache = true;
      experimental-features = [
        "nix-command"
        "cgroups"
        "flakes"
        "pipe-operators"
      ];
      trusted-users = [
        "root"
        "@build"
        "@wheel"
        "@admin"
      ];
      warn-dirty = false;
      substituters = [
        "https://cache.nixos.org"
        "https://cache.numtide.com"
        "https://cachemeral.cachix.org"
        "https://nvf.cachix.org"
      ];
      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "cachemeral.cachix.org-1:sna/8t0vcw1ZwpocvCSLIYmEP5XcishTkCOybV0Hh44="
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
        "nvf.cachix.org-1:GMQWiUhZ6ux9D5CvFFMwnc2nFrUHTeGaXRlVBXo+naI="
      ];

      builders-use-substitutes = true;
      flake-registry = "";
      http-connections = 50;
      show-trace = true;
      use-cgroups = true;
      use-xdg-base-directories = true;
    };
  };
}
