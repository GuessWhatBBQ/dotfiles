{
  inputs,
  pkgs,
  ...
}:
{
  imports = [
    inputs.nix4nvchad.homeManagerModules.default
  ];

  programs.nvchad = {
    enable = true;
    extraPackages = with pkgs; [ ];
    hm-activation = true;
    backup = false;
  };

  # Required since nix4nvchad home-manager module does not provide the
  # default editor config
  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
  };
}
