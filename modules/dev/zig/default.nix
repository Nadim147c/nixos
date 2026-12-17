{ lib, ... }:
{
  flake.tree.nixos.dev.zig =
    { pkgs, ... }:
    {
      packages = lib.singleton pkgs.zig_0_17;
    };
}
