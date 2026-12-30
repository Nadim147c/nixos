{ lib, ... }:
let
  inherit (lib.attrsets) genAttrs;
  inherit (lib.meta) getExe;
  inherit (lib.trivial) const;

  enabled.enable = true;
  makeEnabled = names: genAttrs names (const enabled);
in
{
  perSystem = { self', inputs', ... }: {
    packages.nib = inputs'.nib.packages.default;
    treefmt = {
      projectRootFile = "flake.nix";

      programs = makeEnabled [
        "nixfmt"
        "gofumpt"
        "shellcheck"
        "shfmt"
        "just"
        "qmlformat"
        "stylua"
        "taplo"
        "keep-sorted"
        "actionlint"
      ];

      settings = {
        excludes = [ "vendor/*" ];
        formatter = {
          nib = {
            command = getExe inputs'.nib.packages.default;
            options = [ "check" ];
            includes = [ "*.nix" ];
          };
          "topiary-nushell" = {
            command = getExe self'.packages.nu-formatter;
            options = [ "format" ];
            includes = [ "*.nu" ];
          };
        };
      };
    };
  };
}
