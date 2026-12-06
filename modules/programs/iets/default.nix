{ inputs, lib, ... }: {
  flake.tree.nixos.base.iets = {
    imports = lib.singleton inputs.iets.nixosModules.default;
    iets.direnv.enable = false;
  };
}
