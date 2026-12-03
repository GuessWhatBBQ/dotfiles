{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  colors =
    (lib.importJSON "${config.catppuccin.sources.palette}/palette.json")
    .${config.catppuccin.flavor}.colors;
  rgb = name: with colors.${name}.rgb; "${toString r}, ${toString g}, ${toString b}";

  palette = {
    black = "surface1";
    red = "red";
    green = "green";
    yellow = "yellow";
    blue = "blue";
    magenta = "pink";
    cyan = "teal";
    light-grey = "subtext1";
    dark-grey = "surface2";
    light-red = "red";
    light-green = "green";
    light-yellow = "yellow";
    light-blue = "blue";
    light-magenta = "pink";
    light-cyan = "teal";
    white = "subtext0";
    foreground = "text";
    background = "base";
  };
in
{
  imports = [
    inputs.bootvine.nixosModules.default
    # palette only; catppuccin.enable stays off
    inputs.catppuccin.nixosModules.catppuccin
  ];

  catppuccin = {
    flavor = "mocha";
    # silences catppuccin/nix's auto-enroll warning
    autoEnable = false;
  };

  services.bootvine = {
    enable = true;
    settings.timing = {
      keep-final-frame-for = "1500ms";
      wait-for-display-manager = "10s";
    };
  };

  # switch-to-configuration restarts sysinit.target on every switch, which
  # re-pulls bootvine; its kmscon wrapper grabs tty12 (--switchvt) before
  # bootvine notices boot is over, blanking the session. Only run during boot.
  systemd.services.bootvine.serviceConfig.ExecCondition =
    let
      systemctl = lib.getExe' config.systemd.package "systemctl";
    in
    "${pkgs.runtimeShell} -c 'case $(${systemctl} is-system-running) in initializing|starting) exit 0;; *) exit 1;; esac'";

  boot.kernelParams = [
    "quiet"
    "systemd.show_status=auto"
    "rd.systemd.show_status=auto"
    "udev.log_level=err"
    "rd.udev.log_level=err"
  ];

  console = {
    earlySetup = true;
    packages = [ pkgs.terminus_font ];
    font = "ter-v24n";
  };

  services.kmscon = {
    enable = true;
    useXkbConfig = true;
    config = {
      # GL renderer blurs text on the low-DPI BenQ
      hwaccel = false;
      gpus = "primary";
      font-engine = "freetype";
      font-name = "FiraCode Nerd Font Mono";
      font-size = 20;
      term = "xterm-256color";
      sb-size = 10000;
      palette = "custom";
    }
    // lib.mapAttrs' (slot: color: lib.nameValuePair "palette-${slot}" (rgb color)) palette;
  };

  fonts.packages = [ pkgs.nerd-fonts.fira-code ];
}
