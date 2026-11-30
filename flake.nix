{
  description = "Your new nix config";

  inputs = {
    # Nixpkgs
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";

    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    # Home manager
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    ags = {
      url = "github:Aylur/ags";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    catppuccin = {
      url = "github:catppuccin/nix/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix4nvchad = {
      url = "github:nix-community/nix4nvchad";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia.url = "github:noctalia-dev/noctalia/cachix";
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-unstable,
      ...
    }@inputs:
    let
      inherit (self) outputs;
    in
    {
      # Custom packages and modifications, exported as overlays
      overlays = import ./overlays { inherit inputs; };
      # NixOS configuration entrypoint
      # Available through 'nixos-rebuild --flake .#your-hostname'
      nixosConfigurations = {
        nixos = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs outputs;
          };
          modules = [ ./hosts/default.nix ];
        };
      };

      # Standalone home-manager configuration entrypoint.
      # Available through 'home-manager switch --flake .#hostname'
      homeConfigurations =
        let
          # Same shell/packages for each Kali account; only the user differs.
          mkKali =
            username: homeDirectory: extraModules:
            inputs.home-manager.lib.homeManagerConfiguration {
              pkgs = import nixpkgs {
                system = "x86_64-linux";
                overlays = [ outputs.overlays.unstable-packages ];
                config.allowUnfree = true;
              };
              extraSpecialArgs = {
                inherit inputs outputs;
              };
              modules = [
                ./hosts/kali.nix
                { home = { inherit username homeDirectory; }; }
              ]
              ++ extraModules;
            };
        in
        {
          kali = mkKali "kali" "/home/kali" [ ];
          # As root: `home-manager switch --flake .#kali-root`
          kali-root = mkKali "root" "/root" [
            (
              { lib, ... }:
              {
                # root's ~/.nix-profile is /nix/var/nix/profiles/default, the
                # installer's profile that provides nix and the daemon. Keep
                # home-manager's packages in ~/.local/state/nix/profile instead.
                nix.settings.use-xdg-base-directories = true;

                # For root, nix itself points that new link at the system
                # profile too, and home-manager installs with a bare
                # `nix-env -i`. Repoint it at a profile of root's own first.
                home.activation.ownNixProfile = lib.hm.dag.entryBefore [ "installPackages" ] ''
                  stateDir="''${XDG_STATE_HOME:-$HOME/.local/state}/nix"
                  target="$stateDir/profiles/profile"
                  if [[ "$(readlink "$stateDir/profile")" != "$target" ]]; then
                    run mkdir -p "$stateDir/profiles"
                    run ln -sfn "$target" "$stateDir/profile"
                  fi
                  # The legacy ~/.nix-profile link only points at the installer's
                  # profile, which nix-daemon.sh puts on PATH anyway; with both
                  # links present it warns on every shell.
                  if [[ -L $HOME/.nix-profile \
                     && "$(realpath "$HOME/.nix-profile")" == "$(realpath /nix/var/nix/profiles/default)" ]]; then
                    run rm "$HOME/.nix-profile"
                  fi
                '';
              }
            )
          ];
        };
    };
}
