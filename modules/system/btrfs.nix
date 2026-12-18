# Generic btrfs maintenance. Per-host subvolumes/snapper configs live with the host.
{
  flake.modules.nixos.btrfs =
    { pkgs, ... }:
    {
      services.btrfs.autoScrub = {
        enable = true;
        interval = "monthly";
        fileSystems = [ "/" ];
      };

      services.snapper = {
        snapshotInterval = "hourly";
        cleanupInterval = "1d";
      };

      environment.systemPackages = with pkgs; [
        btrfs-progs
        btrfs-assistant
        compsize
      ];
    };
}
