{ lib, pkgs, ... }:
let
  sourceNix = ''
    if [[ -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]]; then
      . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
      unset __ETC_PROFILE_NIX_SOURCED
    fi
    typeset -U path
  '';
in
{
  imports = [
    ../../home-manager/modules/non-nixos
    ../../home-manager/modules/cli
    ../../home-manager/modules/wezterm
  ];

  home = {
    username = lib.mkDefault "kali";
    homeDirectory = lib.mkDefault "/home/kali";
  };

  nixpkgs.config.allowUnfree = true;

  programs.zsh = {
    envExtra = sourceNix;
    initContent = lib.mkOrder 500 sourceNix;
  };

  programs.wezterm.settings.window_decorations = lib.mkForce "TITLE | RESIZE";

  fonts.fontconfig.enable = true;
  home.packages = with pkgs; [
    penelope

    nerd-fonts.fira-mono
    nerd-fonts.symbols-only
    dejavu_fonts
    noto-fonts
  ];

  home.stateVersion = "26.05";
}
