{
  # Enable networking
  networking.networkmanager.enable = true;
  networking.hostName = "nixos";

  networking.firewall = {
    enable = true;
    allowedTCPPorts = [
      51923 # miniserve
    ];
    allowedTCPPortRanges = [ ];
    allowedUDPPortRanges = [ ];
  };
}
