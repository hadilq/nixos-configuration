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
    hostName = "macy";
    networkmanager.enable = true;
    useDHCP = false;
    interfaces.wlp3s0.useDHCP = true;

    nameservers = [ "1.1.1.1" "1.0.0.1" ];
    firewall = {
      enable = true;
      allowPing = false;
      allowedTCPPorts = [];
      allowedUDPPorts = [];
    };
    # run ifconfig to find the name of your wifi interface
    interfaces.wlp3s0.ipv4.addresses = [{
      address = address;
      prefixLength = 28;
    }];
  };
}
