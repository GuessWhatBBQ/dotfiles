{
  inputs,
  outputs,
  lib,
  pkgs,
  ...
}:
let
  # attr:    package attribute name in nixpkgs
  # version: first release with the feature we need
  # feature: what that release brings (shown in the warning)
  # input:   flake input it replaces, if any (otherwise it's an overlay package)
  watched = [
    {
      attr = "bootvine";
      version = "0.3.0";
      feature = "base16 themes (services.bootvine.theme) and kmscon mode in the NixOS module";
      input = "bootvine";
    }
  ];

  # Flake inputs that don't stand in for a nixpkgs package.
  notWatchedInputs = [
    "self"
    "catppuccin"
    "home-manager"
    "nix4nvchad"
    "nix-index-database"
    "nixpkgs"
    "nixpkgs-unstable"
    "noctalia"
  ];

  channels = {
    "nixos-26.11" = pkgs;
    "nixos-unstable" = pkgs.unstable;
  };

  # --- coverage -------------------------------------------------------------

  # Packages our overlays override (overlay bodies don't depend on final/prev
  # for their attr names, so dummy args are fine).
  overlayPkgs =
    builtins.attrNames (outputs.overlays.modified-packages { } { })
    ++ builtins.attrNames (outputs.overlays.modified-unstable-packages { } { }).modified;

  watchedAttrs = map (w: w.attr) watched;
  watchedInputs = lib.concatMap (w: lib.optional (w ? input) w.input) watched;

  uncovered =
    map (a: "upstream-watch: overlay package '${a}' has no entry in nixos/modules/upstream-watch.") (
      lib.subtractLists watchedAttrs overlayPkgs
    )
    ++ map (
      i:
      "upstream-watch: flake input '${i}' has no entry in nixos/modules/upstream-watch "
      + "(add one, or list it in notWatchedInputs)."
    ) (lib.subtractLists (watchedInputs ++ notWatchedInputs) (builtins.attrNames inputs));

  # --- per-entry check ------------------------------------------------------

  # { status = "missing" | "throws" | "ok"; version; } for `attr` in `set`.
  lookup =
    set: attr:
    if !(set ? ${attr}) then
      { status = "missing"; }
    else
      let
        r = builtins.tryEval (set.${attr}.version or null);
      in
      if !r.success then
        { status = "throws"; }
      else if r.value == null then
        { status = "throws"; } # exists but has no version
      else
        {
          status = "ok";
          version = r.value;
        };

  # Snapshot versions ("0-unstable-2026-…", "unstable-…") don't compare
  # meaningfully against a release number.
  isSnapshot = v: lib.hasInfix "unstable" v || builtins.match "[0-9].*" v == null;

  dropHint =
    w:
    if w ? input then
      "the '${w.input}' flake input"
    else
      "the ${w.attr} override in overlays/default.nix";

  check =
    w:
    let
      results = lib.mapAttrs (_: set: lookup set w.attr) channels;
      byStatus = s: lib.filterAttrs (_: r: r.status == s) results;
      ok = byStatus "ok";

      hits = lib.filterAttrs (_: r: !(isSnapshot r.version) && lib.versionAtLeast r.version w.version) ok;
      snapshots = lib.filterAttrs (_: r: isSnapshot r.version) ok;
      throws = byStatus "throws";

      list = f: s: lib.concatStringsSep ", " (lib.mapAttrsToList f s);
    in
    lib.optional (hits != { }) (
      "upstream-watch: ${w.attr} >= ${w.version} (${w.feature}) is now packaged in "
      + list (ch: r: "${ch} (${r.version})") hits
      + "; you can remove ${dropHint w}."
    )
    ++ lib.optional (snapshots != { }) (
      "upstream-watch: ${w.attr} is a snapshot in "
      + list (ch: r: "${ch} (${r.version})") snapshots
      + "; can't compare to ${w.version}, check by hand whether it has: ${w.feature}."
    )
    ++ lib.optional (throws != { }) (
      "upstream-watch: pkgs.${w.attr} fails to evaluate in "
      + list (ch: _: ch) throws
      + " (removed or renamed?); fix the attr name in nixos/modules/upstream-watch."
    );
in
{
  warnings = uncovered ++ lib.concatMap check watched;
}
