{ lib, ... }:

{
  perSystem = { inputs', ... }: {
    packages.fast-nix-gc = inputs'.fast-nix-gc.packages.default;
  };

  flake.tree.nixos.base.fast-nix-gc = { self', ... }: {
    packages = lib.singleton self'.packages.fast-nix-gc;
  };
}
