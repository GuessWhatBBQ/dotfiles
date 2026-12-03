{ pkgs, ... }:
{
  # virtualisation.vmware.host.enable = true;
  virtualisation.vmware.host.package = pkgs.unstable.vmware-workstation;
  boot.kernelParams = [ "transparent_hugepage=never" ];
  programs.virt-manager.enable = true;
  virtualisation.libvirtd = {
    enable = true;
    allowedBridges = [
      "virbr0"
    ];
    # https://wiki.nixos.org/wiki/Virt-manager#Shared_folders
    # Note: You still need to mount the shared folder in the VM
    # e.g.: sudo mount -t virtiofs shared_folder ~/shared_folder
    qemu.vhostUserPackages = with pkgs; [ virtiofsd ];
  };
  virtualisation.spiceUSBRedirection.enable = true;

  virtualisation.docker = {
    enable = true;
    enableOnBoot = false;
    daemon.settings = {
      experimental = true;
      data-root = "/mnt/Data2/Docker";
    };
  };
}
