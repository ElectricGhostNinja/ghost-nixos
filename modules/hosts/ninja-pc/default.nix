# Ninja-PC — Ryzen 9 9950X / RX 9070 XT desktop.
# Composes features into a host and exposes nixosConfigurations.Ninja-PC.
{ inputs, config, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  flake.nixosConfigurations.Ninja-PC = inputs.nixpkgs.lib.nixosSystem {
    modules = [ nixos.ninja-pc ];
  };

  flake.modules.nixos.ninja-pc = {
    imports = with nixos; [
      # system
      nix
      base
      boot
      btrfs
      performance
      # desktop — both: pick Plasma or Umbriel/Noctalia at login.
      # Drop `plasma` to go Noctalia-only (noctalia-greeter takes over).
      plasma
      noctalia
      audio
      fonts
      bluetooth
      printing
      # programs
      apps
      gaming
      jellyfin
      # users
      ghost
    ];

    networking.hostName = "Ninja-PC";
    nixpkgs.hostPlatform = "x86_64-linux";

    programs.nh.flake = "/home/ghost/nixos-config";

    # Set once at install time; don't change it on upgrades.
    system.stateVersion = "26.11";
  };
}
