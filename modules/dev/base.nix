{
  flake.tree.nixos.dev.base-devel = # Shoutout to archlinux
    { pkgs, ... }:
    {
      packages = builtins.attrValues {
        inherit (pkgs)
          # keep-sorted start
          curl
          gcc
          gnumake
          just
          sd
          skim
          tree
          unzip
          xh
          # keep-sorted end
          ;
        inherit (pkgs.unstable) tack;
      };
    };
}
