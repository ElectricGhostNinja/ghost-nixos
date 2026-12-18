# Disk layout for the internal Kingston NV3 1TB. THIS DISK IS WIPED ON INSTALL.
# btrfs subvolumes: only what matters on NixOS (system rollback = generations,
# so only /home is snapshotted; anything that's its own subvolume is excluded).
# Note: compress/noatime are filesystem-wide in btrfs — first mount wins.
{ inputs, ... }:
{
  flake.modules.nixos.ninja-pc = {
    imports = [ inputs.disko.nixosModules.disko ];

    disko.devices.disk.main = {
      type = "disk";
      device = "/dev/disk/by-id/nvme-KINGSTON_SNV3S1000G_50026B7687197011";
      content = {
        type = "gpt";
        partitions = {
          ESP = {
            size = "4G";
            type = "EF00";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
              mountOptions = [
                "fmask=0077"
                "dmask=0077"
              ];
            };
          };
          root = {
            size = "100%";
            content = {
              type = "btrfs";
              extraArgs = [
                "-f"
                "-L"
                "nixos"
              ];
              subvolumes =
                let
                  opts = [
                    "compress=zstd:1"
                    "noatime"
                  ];
                  sv = mountpoint: {
                    inherit mountpoint;
                    mountOptions = opts;
                  };
                in
                {
                  "@" = sv "/";
                  "@nix" = sv "/nix"; # rebuildable, never snapshotted
                  "@log" = sv "/var/log";
                  "@home" = sv "/home";
                  "@home-snapshots" = sv "/home/.snapshots"; # snapper's .snapshots for /home
                  # Separate subvolume => excluded from /home snapshots (cache churn)
                  "@home-cache" = sv "/home/ghost/.cache";
                  # Swapfile for hibernation (zram can't hibernate). disko creates it
                  # NOCOW via `btrfs filesystem mkswapfile`. Lower priority than zram
                  # (5) so day-to-day swapping still goes to zram first.
                  "@swap" = {
                    mountpoint = "/.swapvol";
                    mountOptions = [ "noatime" ];
                    swap.swapfile = {
                      size = "32G";
                      priority = 1;
                    };
                  };
                };
            };
          };
        };
      };
    };

    # Mount points inside a home dir are created root-owned; hand them to ghost.
    systemd.tmpfiles.rules = [
      "d /home/ghost 0700 ghost users -"
      "d /home/ghost/.cache 0700 ghost users -"
    ];

    # Hibernation: systemd stores the swapfile location in the HibernateLocation
    # EFI variable and the systemd initrd resumes from it — no resume_offset needed.

    # Hourly snapshots of /home (system rollback is handled by NixOS generations).
    services.snapper.configs.home = {
      SUBVOLUME = "/home";
      ALLOW_USERS = [ "ghost" ];
      TIMELINE_CREATE = true;
      TIMELINE_CLEANUP = true;
      TIMELINE_LIMIT_HOURLY = 6;
      TIMELINE_LIMIT_DAILY = 7;
      TIMELINE_LIMIT_WEEKLY = 4;
      TIMELINE_LIMIT_MONTHLY = 2;
      TIMELINE_LIMIT_YEARLY = 0;
    };
  };
}
