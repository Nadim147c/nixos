{
  flake.tree.nixos.base.appimage = {
    programs.appimage = {
      enable = true;
      binfmt = true;
    };
  };
}
