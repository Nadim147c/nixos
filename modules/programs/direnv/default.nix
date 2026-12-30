{
  flake.tree.nixos.dev.direnv = {
    programs.direnv = {
      enable = true;
      silent = true;
      nix-direnv.enable = false;
      loadInNixShell = true;
      enableBashIntegration = true;
      enableFishIntegration = true;
      enableZshIntegration = true;
    };
  };
}
