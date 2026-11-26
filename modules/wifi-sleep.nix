{ pkgs, ... }:
{
  # BCM43602 (brcmfmac) often fails to resume after S3: the firmware
  # stops answering, scans return errors, and only a driver reload or
  # reboot brings the radio back. Unload the modules before sleep so
  # resume can reinitialize the firmware. These commands hook into the
  # existing sleep-actions service (before sleep.target / on resume).
  powerManagement.powerDownCommands = ''
    ${pkgs.kmod}/bin/rmmod brcmfmac_wcc || true
    ${pkgs.kmod}/bin/rmmod brcmfmac || true
    ${pkgs.kmod}/bin/rmmod brcmutil || true
  '';

  powerManagement.resumeCommands = ''
    ${pkgs.kmod}/bin/modprobe brcmfmac
    ${pkgs.systemd}/bin/systemctl --no-block restart wpa_supplicant.service || true
    if ${pkgs.systemd}/bin/systemctl is-enabled NetworkManager.service >/dev/null 2>&1; then
      ${pkgs.systemd}/bin/systemctl --no-block restart NetworkManager.service || true
    fi
  '';
}
