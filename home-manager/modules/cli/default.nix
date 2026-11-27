{ inputs, ... }:
{
  imports = [
    inputs.nix-index-database.homeModules.nix-index
    ../direnv
    ../eza
    ../git
    ../starship
    ../vim
    ../yazi
    ../zsh
  ];

  programs.nix-index.enable = true;
  programs.nix-index-database.comma.enable = true;
  programs.nh.enable = true;
  programs.bat.enable = true;
  programs.btop.enable = true;
  programs.aria2.enable = true;
  programs.ranger.enable = true;
}
