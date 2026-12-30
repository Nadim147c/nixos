{ lib, ... }:
let
  inherit (lib.modules) mkAfter;
  inherit (lib.lists) singleton;
  inherit (lib.strings) concatMapAttrsStringSep;
  inherit (lib.x) opt;
in
{

  flake.tree.nixos.base.common =
    { config, pkgs, ... }:
    let
      makeFishInitScript = pkgs.mkInitScript {
        extension = "fish";
        targetShell = pkgs.fish;
        userDirs = {
          home = config.hj.directory;
          config = config.hj.xdg.config.directory;
          cache = config.hj.xdg.cache.directory;
          data = config.hj.xdg.data.directory;
          state = config.hj.xdg.state.directory;
        };
      };
      makeSource = name: value: "source ${makeFishInitScript name value}";
      extraInit = concatMapAttrsStringSep "\n" makeSource config.programs.fish.init;
    in
    {
      options.programs.fish.init = opt.attrs.block { };
      config = {
        programs.fish.interactiveShellInit = mkAfter extraInit;
      };
    };

  flake.tree.nixos.base.fish = {

    environment.pathsToLink = singleton "/share/fish";

    programs.fish = {
      enable = true;
      useBabelfish = true;
      generateCompletions = false;
      interactiveShellInit = /* fish */ ''
        set -U fish_greeting
        set fish_color_command blue --bold
        set fish_color_redirection yellow --bold
        set fish_color_option red
        set fish_pager_color_prefix green --bold
        set fish_pager_color_completion blue --bold
        set fish_pager_color_description white --bold

        fish_vi_key_bindings --no-erase
      '';
    };

  };
}
