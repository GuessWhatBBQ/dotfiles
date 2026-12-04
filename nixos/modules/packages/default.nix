{ lib, pkgs, ... }:
{

  programs.bandwhich.enable = true;
  programs.firefox.enable = true;
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
    withUWSM = true;
    package = pkgs.unstable.hyprland;
    portalPackage = pkgs.unstable.xdg-desktop-portal-hyprland;
  };
  programs.kdeconnect = {
    enable = true;
    package = lib.mkForce null; # Home Manager provides it
  };
  programs.noisetorch.enable = true;
  programs.zsh.enable = true;

  environment.systemPackages = with pkgs; [
    audacity
    awww
    baobab
    brightnessctl
    darktable
    ddcutil
    discord
    foliate
    gimp-with-plugins
    godot
    google-chrome
    grimblast
    kile
    libinput
    libreoffice
    logseq
    maestral-gui
    miniserve
    ncdu
    nomacs
    nwg-look
    pear-desktop
    p7zip
    playerctl
    progress
    pulsemixer
    qalculate-qt
    qbittorrent
    satty
    wl-clipboard-rs
  ];
}
