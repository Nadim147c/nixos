{ lib, ... }:
{
  flake.tree.nixos.hack.morphe = { pkgs, ... }: {
    packages = lib.singleton pkgs.unstable.morphe-desktop;
  };
}
