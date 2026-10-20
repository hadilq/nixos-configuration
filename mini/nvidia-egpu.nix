{
  config,
  pkgs,
  lib,
  ...
}:
{
  nixpkgs.config.allowUnfree = true;
  hardware.nvidia = {
    modesetting.enable = true;
    open = true;
    package = config.boot.kernelPackages.nvidiaPackages.production;
    powerManagement.enable = true;
    forceFullCompositionPipeline = true;
    prime = {
      sync.enable = true;
      offload.enable = false;
      offload.enableOffloadCmd = false;
      allowExternalGpu = true;
      nvidiaBusId = "PCI:1@0:0:0";
      # sometimes it's like this: "PCI:8@0:0:0";
      amdgpuBusId = "PCI:231@0:0:0";
    };
  };
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia-container-toolkit.enable = true;
  environment = {
    systemPackages = with pkgs; [
      nvidia-container-toolkit
    ];
  };

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  systemd.services.cdi-nvidia-strip-glibc = {
    description = "Copy CDI nvidia spec to /etc/cdi and strip glibc mounts";

    after = [ "nvidia-container-toolkit-cdi-generator.service" ];
    requires = [ "nvidia-container-toolkit-cdi-generator.service" ];
    # Re-run whenever the generator (re)runs, and on every boot
    wantedBy = [ "multi-user.target" "nvidia-container-toolkit-cdi-generator.service" ];
    partOf = [ "nvidia-container-toolkit-cdi-generator.service" ];

    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };

    script = ''
      set -euo pipefail

      SRC="/run/cdi/nvidia-container-toolkit.json"
      DST="/etc/cdi/nvidia-container-toolkit.json"

      for i in $(seq 1 30); do
        [ -f "$SRC" ] && break
        echo "Waiting for $SRC ... ($i/30)"
        sleep 1
      done
      [ -f "$SRC" ] || { echo "ERROR: $SRC not found"; exit 1; }

      mkdir -p /etc/cdi
      TMP="$(mktemp /etc/cdi/.nvidia-cdi.XXXXXX)"

      # Strip glibc mounts from top-level and per-device containerEdits
      ${pkgs.jq}/bin/jq '
        (.. | objects | select(has("mounts")) | .mounts) |= map(
          select(
            ((.hostPath      // "") | test("glibc"; "i") | not) and
            ((.containerPath // "") | test("glibc"; "i") | not) and
            ((.containerPath // "") | test("egl_external_platform\\.d") | not)
          )
        )
      ' "$SRC" > "$TMP"

      chmod 644 "$TMP"
      mv -f "$TMP" "$DST"   # atomic replace
      echo "Wrote $DST"
    '';
  };

  virtualisation.containers.containersConf.settings = {
    engine = {
      cdi_spec_dirs = lib.mkForce [ "/etc/cdi" ]; # drop /var/run/cdi entirely
    };
  };
}
