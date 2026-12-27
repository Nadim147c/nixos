{
  perSystem =
    {
      pkgs,
      self',
      inputs',
      ...
    }:
    {
      packages = {
        fast-switch = pkgs.writeShellApplication {
          name = "fast-switch";
          runtimeInputs = builtins.attrValues {
            inherit (inputs'.iets.packages) default;
            inherit (pkgs) coreutils dix;
          };
          text = ''
            out_link="$(mktemp -u "/tmp/iets-toplevel.XXXXXX")"
            trap 'rm -f "$out_link"' EXIT

            iets build ".#nixosConfigurations.$(hostname).config.system.build.toplevel" --out-link "$out_link" "$@"
            new_drv="$(readlink -f "$out_link")"
            current_drv="$(readlink -f /nix/var/nix/profiles/system)"

            if [ "$current_drv" != "$new_drv" ]; then
              dix diff "$current_drv" "$new_drv"

              sudo nix-env -p /nix/var/nix/profiles/system --set "$new_drv"

              sudo systemd-run --scope --quiet "$new_drv/bin/switch-to-configuration" test
              sudo systemd-run --scope --quiet "$new_drv/bin/switch-to-configuration" boot
            fi
          '';
        };
      };

      devShells.default = pkgs.mkShell {
        name = "nixos";
        nativeBuildInputs = builtins.attrValues {
          inherit (pkgs)
            lua-language-server
            nh
            nix-fast-build
            nixd
            nixfmt
            stylua
            statix
            fortune
            pkg-config
            ;
          inherit (pkgs.qt6) qtshadertools;
          inherit (self'.packages) fast-switch nu-formatter;
          quickshell-dev = pkgs.writeShellScriptBin "quickshell-dev" ''
            systemctl --user stop quickshell.service
            trap 'systemctl --user restart quickshell.service' EXIT
            quickshell -p modules/programs/quickshell/shell.qml
          '';
          quickshell-debug = pkgs.writeShellScriptBin "quickshell-debug" ''
            systemctl --user stop quickshell.service
            trap 'systemctl --user restart quickshell.service' EXIT
            quickshell --debug=6767 --waitfordebug -p modules/programs/quickshell/shell.qml
          '';
        };
        buildInputs = with pkgs; [
          nim
          procps
          pkg-config
        ];
      };
    };
}
