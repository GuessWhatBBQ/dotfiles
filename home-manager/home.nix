{
  imports = [
    ./modules/default.nix
  ];

  home = {
    username = "guesswhatbbq";
    homeDirectory = "/home/guesswhatbbq";
  };

  dconf.settings = {
    "org/virt-manager/virt-manager/connections" = {
      autoconnect = [ "qemu:///system" ];
      uris = [ "qemu:///system" ];
    };
  };

  programs.home-manager.enable = true;
  programs.yt-dlp.enable = true;
  programs.wezterm.enable = true;

  # Nicely reload system units when changing configs
  systemd.user.startServices = "sd-switch";
  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  home.stateVersion = "26.05";
}
