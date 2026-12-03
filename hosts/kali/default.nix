# Standalone home-manager config for a Kali VM: the shell from
# home-manager/modules/cli plus the wezterm config. root.nix is the same setup
# for root.
#
# Install nix with nix-installer (Nix 2.36+), not the scripted
# nixos.org/nix/install: that one makes root's own profile the shared
# /nix/var/nix/profiles/default, and root's packages then clash with nix's.
#   curl -sSfL https://channels.nixos.org/nix-latest/nix-installer | sh -s -- install --enable-flakes
#
# First switch, from a clone of this repo inside the VM:
#   nix run home-manager/release-26.05 -- switch -b backup --flake .#kali
# As root (`sudo -i`), use `.#kali-root` instead, and make zsh root's login
# shell: `chsh -s /usr/bin/zsh root`.
# Afterwards: `home-manager switch --flake .#kali` (or `nh home switch .`)
{ lib, pkgs, ... }:
let
  # nix-daemon.sh sets a once-only guard (__ETC_PROFILE_NIX_SOURCED). If it's
  # left set, Debian's /etc/profile can reset PATH afterwards and the
  # installer's own hooks skip re-adding nix, so drop the guard each time.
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
    # Non-interactive shells too (e.g. `ssh kali some-command`)
    envExtra = sourceNix;
    # Again at the top of .zshrc, after all of Kali's /etc startup files
    # have run, so oh-my-zsh plugins (zoxide, fzf) can find their binaries.
    initContent = lib.mkOrder 500 sourceNix;
  };

  # The main machine runs a tiling WM; Kali's desktop needs a title bar to move
  # windows around.
  programs.wezterm.settings.window_decorations = lib.mkForce "TITLE | RESIZE";

  # Fonts the wezterm config asks for. On NixOS these come from
  # nixos/modules/font; here home-manager installs them for the user.
  fonts.fontconfig.enable = true;
  home.packages = with pkgs; [
    penelope

    nerd-fonts.fira-mono
    nerd-fonts.symbols-only
    dejavu_fonts
    noto-fonts # Noto Sans Bengali
  ];

  # Set to the release this VM was first switched with; don't bump on upgrades.
  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  home.stateVersion = "26.05";
}
