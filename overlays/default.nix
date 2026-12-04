{ inputs, ... }:
let
  modified-unstable-packages = final: prev: {
    modified = { };
  };
in
{
  unstable-packages = final: _prev: {
    unstable = import inputs.nixpkgs-unstable {
      system = final.stdenv.hostPlatform.system;
      config.allowUnfree = true;
      overlays = [ modified-unstable-packages ];
    };
  };

  inherit modified-unstable-packages;

  modified-packages = final: prev: { };
}
