# The Kali setup for root: `home-manager switch --flake .#kali-root`
#
# First switch, from a root shell (`sudo -i`):
#   nix run home-manager/release-26.05 -- switch -b backup --flake .#kali-root
{
  imports = [ ./default.nix ];

  home.username = "root";
  home.homeDirectory = "/root";
}
