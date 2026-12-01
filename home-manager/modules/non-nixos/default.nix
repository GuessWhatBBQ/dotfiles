# Standalone home-manager on a non-NixOS distro, with nix from nix-installer
# `--enable-flakes` (it turns on flakes in /etc/nix/nix.conf). Hosts import this and add their own modules, username, home
# directory and stateVersion.
{ pkgs, outputs, ... }:
{
  nixpkgs.overlays = [ outputs.overlays.unstable-packages ];

  # Fixes XDG_DATA_DIRS, locales, terminfo etc. for nix packages.
  targets.genericLinux.enable = true;

  # Use the nix from the pinned nixpkgs as the client (the installer's daemon
  # keeps running).
  home.packages = [ pkgs.nix ];

  # Puts the `home-manager` CLI on PATH for later switches
  programs.home-manager.enable = true;
}
