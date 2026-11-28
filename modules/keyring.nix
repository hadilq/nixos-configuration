# Secret Service (org.freedesktop.secrets) for the Omarchy/Hyprland session.
#
# Electron/Chromium apps (Signal, browsers, ...) keep their encryption keys in
# the Secret Service through libsecret ("gnome_libsecret" safeStorage backend).
# nixarchy already enables gnome-keyring, and SDDM's PAM stack includes
# `login`, which carries pam_gnome_keyring (login keyring unlocked by the
# password typed at the greeter). This module only makes that explicit, so it
# no longer depends on nixarchy or on cosmic.nix, and adds Seahorse.
#
# Electron picks its backend from XDG_CURRENT_DESKTOP, and "Hyprland" is not
# a desktop it knows, so it falls back to basic_text (key in plain text)
# unless told otherwise. That half lives in the home-manager repo:
# linux/modules/password-store.nix (--password-store=gnome-libsecret).
{ ... }:
{
  services.gnome.gnome-keyring.enable = true;

  # Unlock the login keyring with the greeter password (also applies to
  # SDDM, which includes the `login` PAM service).
  security.pam.services.login.enableGnomeKeyring = true;

  # GUI to inspect keyrings, choose the default one, change its password.
  programs.seahorse.enable = true;
}
