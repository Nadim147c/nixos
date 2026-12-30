{ lib, ... }:
let
  inherit (lib.modules)
    mkIf
    mkMerge
    mkAliasOptionModule
    ;
  inherit (lib.strings) concatMapAttrsStringSep;
  inherit (lib.attrsets) filterAttrs;
  inherit (lib.x) opt;

  isNotNuBuiltin = x: !(builtins.elem x nu-builtins);
  # nu --config /dev/null --env-config /dev/null -c 'help commands | where command_type == built-in | get name | each { split row " " | first }  | sort | uniq | to json' | wl-copy
  nu-builtins = lib.importJSON ./cmds.json;
in
{
  flake.tree.nixos.base.common =
    { config, pkgs, ... }:
    let
      inherit (config.environment) shellAliases;
      cfg = config.programs.nushell;

      makeSource =
        let
          makeNuInitScript = pkgs.mkInitScript {
            extension = "nu";
            targetShell = pkgs.nushell;
            userDirs = {
              home = config.hj.directory;
              config = config.hj.xdg.config.directory;
              cache = config.hj.xdg.cache.directory;
              data = config.hj.xdg.data.directory;
              state = config.hj.xdg.state.directory;
            };
          };
        in
        name: value: "source ${makeNuInitScript name value}";
      extraInit = concatMapAttrsStringSep "\n" makeSource cfg.init;
      sources = lib.concatMapStringsSep "\n" (file: "source ${file}") cfg.sources;
      alias =
        filterAttrs (isNotNuBuiltin |> lib.const) shellAliases
        |> concatMapAttrsStringSep "\n" (name: value: "alias ${name} = ${value}");
    in
    {
      imports = [
        (mkAliasOptionModule
          [ "programs" "nushell" "extraConfig" ]
          [ "programs" "nushell" "interactiveShellInit" ]
        )
      ];
      options.programs.nushell = {
        sources = opt.list.path [ ];
        init = opt.attrs.block { };
      };

      config = mkIf cfg.enable {
        packages = mkIf (cfg.package != null) [ cfg.package ];
        hj.xdg.config.files."nushell/config.nu".text = mkMerge [
          (mkIf (shellAliases != { }) alias)
          (mkIf (cfg.init != { }) extraInit)
          (mkIf (cfg.sources != { }) sources)
          cfg.extraConfig
        ];
      };
    };

  flake.tree.nixos.base.nushell = {
    programs.nushell = {
      enable = true;
      sources = [ ./config.nu ];
    };
  };
}
