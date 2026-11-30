# Standalone home-manager config for a Kali VM. Sets up the shell from
# ../home-manager/modules/cli and the wezterm config.
#
# Inside the VM, from a clone of this repo:
#   nix --extra-experimental-features 'nix-command flakes' \
#     run home-manager/release-26.05 -- switch -b backup --flake .#kali
# Afterwards: `home-manager switch --flake .` (or `nh home switch .`)
#
# home.username/homeDirectory are set per account in flake.nix (mkKali):
#   .#kali       -> kali, /home/kali
#   .#kali-root  -> root, /root. Same setup for root; run the switch as root:
#     sudo -i
#     nix --extra-experimental-features 'nix-command flakes' \
#       run home-manager/release-26.05 -- switch -b backup --flake /home/kali/<repo>#kali-root
#   and make sure root's login shell is zsh: `chsh -s /usr/bin/zsh root`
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
    ../home-manager/modules/cli
    ../home-manager/modules/wezterm
  ];

  # Fixes XDG_DATA_DIRS, locales, terminfo etc. for nix packages on a
  # non-NixOS distro.
  targets.genericLinux.enable = true;

  # Writes ~/.config/nix/nix.conf so flakes (and the direnv `use dev` shells)
  # work without passing --extra-experimental-features every time.
  nix = {
    package = pkgs.nix;
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
  };

  programs.zsh = {
    # Non-interactive shells too (e.g. `ssh kali some-command`)
    envExtra = sourceNix;
    # Again at the top of .zshrc, after all of Kali's /etc startup files have
    # run, so oh-my-zsh plugins (zoxide, fzf) can find their binaries.
    initContent = lib.mkOrder 500 sourceNix;
  };

  # The main machine runs a tiling WM; Kali's desktop needs a title bar to move
  # windows around.
  programs.wezterm.settings.window_decorations = lib.mkForce "TITLE | RESIZE";

  fonts.fontconfig.enable = true;
  home.packages = with pkgs; [
    # Use the nix from the pinned nixpkgs as the client (the installer's
    # daemon keeps running). The installer ships a newer nix whose log
    # messages the pinned nix-output-monitor (used by `nh`) can't parse yet.
    nix

    # Fonts the wezterm config asks for. On the main machine these come from
    # nixos/modules/font; here home-manager installs them for the user.
    nerd-fonts.fira-mono
    nerd-fonts.symbols-only
    dejavu_fonts
    noto-fonts # Noto Sans Bengali
  ];

  # Puts the `home-manager` CLI on PATH for later switches
  programs.home-manager.enable = true;

  # Set to the release this VM was first switched with; don't bump on upgrades.
  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  home.stateVersion = "26.05";
}
