{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    inputs.bootvine.nixosModules.default
    inputs.catppuccin.nixosModules.catppuccin
  ];

  catppuccin = {
    flavor = "mocha";
    autoEnable = false;
  };

  services.bootvine = {
    enable = true;
    theme.name = "catppuccin-${config.catppuccin.flavor}";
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
    };
  };

  fonts.packages = [ pkgs.nerd-fonts.fira-code ];
}
