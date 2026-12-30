{
  self,
  inputs,
  lib,
  ...
}:
let
  inherit (lib) getExe singleton;
in
{
  perSystem = { pkgs, ... }: {
    packages.carapace = inputs.wrappers.lib.wrapPackage {
      inherit pkgs;
      package = pkgs.carapace;
      envDefault = {
        CARAPACE_BRIDGES = "carapace,zsh,fish,bash";
        CARAPACE_MATCH = "1";
      };
    };
  };

  flake.tree.nixos.base.carapace =
    { system, ... }:
    let
      inherit (self.packages.${system}) carapace;
      init = "${getExe carapace} _carapace";
    in
    {
      packages = singleton carapace;
      # The sed expression removes the unncessary add of
      # XDG_CONFIG_HOME/carapace/bin to path
      programs = {
        bash.init.carapace = ''
          ${init} bash
        '';

        zsh.init.carapace = ''
          ${init} zsh
        '';

        fish.init.carapace = ''
          ${init} fish
        '';

        nushell.init.carapace = ''
          ${init} nushell
        '';
      };
    };
}
