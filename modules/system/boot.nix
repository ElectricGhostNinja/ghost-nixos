# Limine + latest kernel + quiet Plymouth boot with systemd initrd.
{
  flake.modules.nixos.boot =
    { pkgs, ... }:
    {
      boot.loader = {
        limine = {
          enable = true;
          efiSupport = true;
          maxGenerations = 10;
        };
        efi.canTouchEfiVariables = true;
        timeout = 3;
      };

      boot.kernelPackages = pkgs.linuxPackages_latest;

      boot.initrd.systemd.enable = true;
      boot.plymouth.enable = true;
      boot.consoleLogLevel = 3;
      boot.initrd.verbose = false;
      boot.kernelParams = [
        "quiet"
        "splash"
        "nowatchdog"
        "udev.log_level=3"
      ];

      boot.tmp.useTmpfs = true;
    };
}
