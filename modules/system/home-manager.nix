# Wires home-manager into NixOS. Users add their own `home-manager.users.<name>`.
{ inputs, ... }:
{
  flake.modules.nixos.home-manager = {
    imports = [ inputs.home-manager.nixosModules.home-manager ];

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      # Existing files that HM wants to manage get renamed instead of failing.
      backupFileExtension = "hm-backup";
    };
  };
}
