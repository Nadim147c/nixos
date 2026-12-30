{ inputs, lib, ... }: {
  flake.tree.nixos.base.iets = {
    imports = lib.singleton inputs.iets.nixosModules.default;
    iets.classic.enable = true;
    iets.direnv.enable = true;
  };
}
