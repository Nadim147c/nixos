{ lib, ... }:
{
  flake.tree.nixos.gui.gnome-keyring = {
    services.gnome.gnome-keyring.enable = true;
  };
}
