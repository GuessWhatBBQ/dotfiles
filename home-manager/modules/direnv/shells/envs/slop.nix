{ pkgs, ... }:
let
  # The Vercel CLI isn't packaged in nixpkgs, so fetch it through bunx on first use.
  # It ships a prebuilt dynamically linked binary, hence the FHS env.
  vercel = pkgs.buildFHSEnv {
    name = "vercel";
    targetPkgs = pkgs: [ pkgs.bun ];
    runScript = "bunx vercel@latest";
  };
in
# Meant to be paired with the node shell (`use dev node slop`).
pkgs.mkShell {
  name = "slop-shell";
  packages = with pkgs; [
    supabase-cli
    vercel
  ];
}
