{
  flake.tree.nixos.dev.js =
    { config, pkgs, ... }:
    {
      packages = with pkgs; [
        bun
        nodejs
      ];
      sessionVariables = {
        NPM_CONFIG_USERCONFIG = pkgs.writeText "npm-config" /* ini */ ''
          min-release-age=7
        '';
        PNPM_HOME = "${config.hj.xdg.data.directory}/pnpm";
      };
    };
}
