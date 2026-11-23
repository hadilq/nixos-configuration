{ config, pkgs, lib, ... }:
{
  programs.nixarchy = {
    enable = true;
    binaryCaches = false;
  };
  services.displayManager.defaultSession = "omarchy";

  programs.hyprland.package = lib.mkForce pkgs.hyprland;
  programs.hyprland.portalPackage = lib.mkForce pkgs.xdg-desktop-portal-hyprland;

  i18n.inputMethod.fcitx5.addons = lib.mkForce [ ];

  # enabled the gpg-agent in the home-manager
  services.gnome.gcr-ssh-agent.enable = false;

  services.resolved.settings.Resolve.LLMNR = "false";
  services.avahi.enable = false;
}
