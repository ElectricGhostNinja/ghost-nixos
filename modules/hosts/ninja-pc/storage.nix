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
