{
  perSystem = { pkgs, inputs', ... }: {
    packages.build-cache = pkgs.writeNuApplication {
      name = "build-cache";
      inheritPath = true;
      runtimeInputs = builtins.attrValues {
        inherit (inputs'.iets.packages) default;
      };
      source = ./build-cache.nu;
    };
  };
}
