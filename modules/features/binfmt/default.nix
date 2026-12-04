{ lib, ... }:
{
  flake.tree.nixos.dev.binfmt = { system, ... }: {
    boot.binfmt.emulatedSystems = lib.lists.remove system [
      # keep-sorted start
      "aarch64-linux"
      "wasm64-wasip1"
      "x86_64-linux"
      "x86_64-windows"
      # keep-sorted end
    ];
  };
}
