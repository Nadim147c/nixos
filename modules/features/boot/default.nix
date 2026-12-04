{
  flake.tree.nixos.base.common = {
    boot = {
      loader.systemd-boot = {
        enable = true;
        configurationLimit = 10;
        consoleMode = "max";
      };
      loader.efi.canTouchEfiVariables = true;
      consoleLogLevel = 0;
    };
  };
}
