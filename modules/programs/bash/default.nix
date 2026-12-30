{ lib, ... }:
let
  inherit (lib.lists) singleton;
  inherit (lib.modules) mkAfter;
  inherit (lib.strings) concatMapAttrsStringSep;
  inherit (lib.x) opt;
in
{
  flake.tree.nixos.base.common =
    { config, pkgs, ... }:
    let
      makeSource =
        let
          makeBashInitScript = pkgs.mkInitScript {
            targetShell = pkgs.bash;
            extension = "bash";
            userDirs = {
              home = config.hj.directory;
              config = config.hj.xdg.config.directory;
              cache = config.hj.xdg.cache.directory;
              data = config.hj.xdg.data.directory;
              state = config.hj.xdg.state.directory;
            };
          };
        in
        name: value: "source ${makeBashInitScript name value}";
      extraInit = concatMapAttrsStringSep "\n" makeSource config.programs.bash.init;
    in
    {
      options.programs.bash.init = opt.attrs.block { };
      config.programs.bash.interactiveShellInit = mkAfter extraInit;
    };

  flake.tree.nixos.base.bash = {
    environment.pathsToLink = singleton "/share/bash-completions";
    programs.bash.enable = true;
  };
}
