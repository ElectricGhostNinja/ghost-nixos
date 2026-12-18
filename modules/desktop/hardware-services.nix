# Bluetooth and printing — small enough to share one file, separate features.
{
  flake.modules.nixos.bluetooth = {
    hardware.bluetooth = {
      enable = true;
      powerOnBoot = true;
    };
  };

  flake.modules.nixos.printing =
    { pkgs, ... }:
    {
      services.printing = {
        enable = true;
        drivers = with pkgs; [
          hplip
          gutenprint
        ];
      };
      programs.system-config-printer.enable = true;
    };
}
