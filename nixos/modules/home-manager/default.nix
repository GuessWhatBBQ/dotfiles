{ inputs, outputs, ... }:
{
  imports = [ inputs.home-manager.nixosModules.home-manager ];
  home-manager = {
    useGlobalPkgs = true;
    extraSpecialArgs = {
      inherit inputs outputs;
    };
    users = {
      guesswhatbbq = import ../../../home-manager/home.nix;
    };
    backupFileExtension = "backup";
  };
}
