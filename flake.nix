{
  # nixConfig = {
  #   # keep-sorted start block=yes
  #   experimental-features = [
  #     "nix-command"
  #     "cgroups"
  #     "flakes"
  #     "pipe-operators"
  #   ];
  #   substituters = [
  #     "https://cache.nixos.org"
  #     "https://cache.numtide.com"
  #     "https://cachemeral.cachix.org"
  #     "https://nvf.cachix.org"
  #   ];
  #   trusted-public-keys = [
  #     "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
  #     "cachemeral.cachix.org-1:sna/8t0vcw1ZwpocvCSLIYmEP5XcishTkCOybV0Hh44="
  #     "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
  #     "nvf.cachix.org-1:GMQWiUhZ6ux9D5CvFFMwnc2nFrUHTeGaXRlVBXo+naI="
  #   ];
  #   # keep-sorted end
  # };
  inputs = {
    # keep-sorted start block=yes
    discord-voice-rpc = {
      url = "https://flakehub.com/f/Nadim147c/discord-voice-rpc/*";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    elephant = {
      url = "github:Nadim147c/elephant";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    fast-nix-gc = {
      url = "github:Mic92/fast-nix-gc";
      inputs.nixpkgs.follows = "unstable";
      inputs.nix-darwin.follows = "";
    };
    flake-parts.url = "github:hercules-ci/flake-parts";
    flake-utils.url = "github:numtide/flake-utils";
    helium = {
      url = "github:amaanq/helium-flake";
      inputs.nixpkgs.follows = "unstable";
    };
    hjem = {
      url = "https://flakehub.com/f/feel-co/hjem/0.*";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    iets = {
      url = "github:numtide/iets";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    import-tree.url = "github:vic/import-tree";
    memify = {
      url = "github:zedxihan/memify";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.topiary-nushell.follows = "topiary-nushell";
      inputs.tree-sitter-nu.follows = "tree-sitter-nu";
    };
    nib = {
      url = "github:manic-systems/nib";
      inputs.nixpkgs.follows = "unstable";
      inputs.fenix.follows = "";
    };
    nix-flatpak.url = "https://flakehub.com/f/gmodena/nix-flatpak/*";
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixcord = {
      url = "github:4evy/nixcord";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        nixpkgs-packages.follows = "unstable";
        nixpkgs-ci.follows = "unstable";
        home-manager.follows = "";
        nix-darwin.follows = "";
        treefmt-nix.follows = "";
      };
    };
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs.url = "https://channels.nixos.org/nixos-26.11/nixexprs.tar.xz";
    nvf = {
      url = "github:notashelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rclone-nix = {
      url = "https://flakehub.com/f/Nadim147c/rclone.nix/*";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rong = {
      url = "https://flakehub.com/f/Nadim147c/rong/*";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "https://flakehub.com/f/Mic92/sops-nix/0.*";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    topiary-nushell = {
      url = "github:blindFS/topiary-nushell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    tree-sitter-nu = {
      url = "github:nushell/tree-sitter-nu";
      flake = false;
    };
    treefmt-nix = {
      url = "https://flakehub.com/f/numtide/treefmt-nix/0.*";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    unstable.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.xz";
    wrappers = {
      url = "github:nix-community/nix-wrapper-modules";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    yankd = {
      url = "github:Nadim147c/yankd";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # keep-sorted end
  };

  outputs =
    inputs:
    let
      # Put our custom lib function under lib.x
      specialArgs.lib = inputs.nixpkgs.lib.extend (final: prev: { x = (import ./lib) final prev; });
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs specialArgs; } (inputs.import-tree ./modules);
}
