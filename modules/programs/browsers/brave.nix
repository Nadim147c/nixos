{ lib, ... }:
{
  flake.tree.nixos.gui.brave = { pkgs, ... }: {
    programs.chromium.policiesDirs = lib.singleton "brave/policies";
    packages = lib.singleton pkgs.brave-origin;
  };
}
