{
  perSystem = { pkgs, self', ... }: {
    packages.qs-wallpaper-list = pkgs.writeNuApplication {
      name = "qs-wallpaper-list";
      runtimeInputs = builtins.attrValues {
        inherit (self'.packages) xdg-base-dir;
        inherit (pkgs) imagemagick;
      };
      source = ./qs-wallpaper-list.nu;
    };
  };
}
