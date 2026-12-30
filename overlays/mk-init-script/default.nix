_: _: pkgs: {
  mkInitScript =
    {
      extension,
      targetShell,
      userDirs,
    }:
    name: initScript:
    pkgs.callPackage ./package.nix {
      inherit
        extension
        targetShell
        userDirs
        name
        initScript
        ;
    };
}
