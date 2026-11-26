{ config, pkgs, lib, ...}:
let
  address = "192.168.2.1";
  port = 123;
in
{
  # Enable the OpenSSH daemon.
  services.openssh = {
    enable = false;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
    };
    listenAddresses = [
      {
        addr = address;
        port = port;
      }
    ];
  };

  services.resolved.fallbackDns = [ "9.9.9.9" ];

  networking = {
    hostName = "darter";
    networkmanager.enable = true;

    useDHCP = lib.mkDefault false;
    interfaces.enp12s0.useDHCP = lib.mkDefault true;
    interfaces.wlp0s20f3.useDHCP = lib.mkDefault true;

    nameservers = [ "1.1.1.1" "1.0.0.1" ];
    firewall = {
      enable = true;
      allowPing = false;
      allowedTCPPorts = [];
      allowedUDPPorts = [];
    };
    # run ifconfig to find the name of your wifi interface
    interfaces.wlp0s20f3.ipv4.addresses = [{
      address = address;
      prefixLength = 28;
    }];
  };
}
