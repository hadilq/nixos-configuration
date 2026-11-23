{ config, pkgs, ... }:
{
  services = {
    desktopManager.cosmic.enable = true;
    displayManager.cosmic-greeter.enable = true;
  };

  services.gnome.gnome-keyring.enable = true;
}
