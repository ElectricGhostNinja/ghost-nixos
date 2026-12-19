# Limine + latest kernel + quiet Plymouth boot.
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

      # (systemd initrd is the only initrd on current nixpkgs; nothing to enable)
      boot.plymouth.enable = true;
      boot.consoleLogLevel = 3;
      boot.kernelParams = [
        "quiet"
        "splash"
        "nowatchdog"
        "udev.log_level=3"
      ];

      boot.tmp.useTmpfs = true;
    };
}
