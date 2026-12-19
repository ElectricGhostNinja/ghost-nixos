# External USB drives — NOT touched by disko. Same mount points as on CachyOS.
# nofail + automount: boot never waits on them; they mount on first access.
{
  flake.modules.nixos.ninja-pc =
    let
      opts = [
        "nofail"
        "nosuid"
        "nodev"
        "x-systemd.automount"
        "x-systemd.device-timeout=5s"
        "x-gvfs-show"
      ];
    in
    {
      fileSystems = {
        # Steam library: /mnt/STEAM GAMES/SteamLibrary (51 games, ~1.3T).
        # Plug in any time: the automount fires on first access, and Steam's
        # bubblewrap sandbox binds /mnt with slave propagation, so a mount that
        # appears after Steam started is still visible inside it.
        # Needs exec (no `noexec`) for Proton. Files are owned by uid 1000 = ghost.
        # One-time after install: Steam → Settings → Storage → Add Drive →
        #   /mnt/STEAM GAMES/SteamLibrary   (Steam finds the existing games)
        "/mnt/STEAM GAMES" = {
          device = "/dev/disk/by-uuid/a431e0ab-1dbd-4d25-bc2c-b23ecb058b64";
          fsType = "ext4";
          options = opts;
        };
        "/mnt/Media-2" = {
          device = "/dev/disk/by-uuid/c337f66e-a46b-491b-b44d-1e5012a15b0b";
          fsType = "ext4";
          options = opts;
        };
        # Wasn't plugged in during the survey; mounted by label.
        "/mnt/Media-1" = {
          device = "/dev/disk/by-label/Media-1";
          fsType = "auto";
          options = opts;
        };
        "/mnt/Dominick's stuff" = {
          device = "/dev/disk/by-uuid/6a3f66357bfdf665";
          fsType = "udf";
          options = opts;
        };
      };
    };
}
