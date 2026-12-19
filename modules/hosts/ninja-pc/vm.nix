# Test VM with the real disko layout (only affects the VM, never the real system):
#   nix build .#nixosConfigurations.Ninja-PC.config.system.build.vmWithDisko
#   ./result/bin/disko-vm
# Log in as ghost / changeme. The VM boots the kernel directly, so Limine itself
# isn't exercised here — everything else (partitioning, mounts, swapfile,
# home-manager, Plasma, hibernate) is.
{
  flake.modules.nixos.ninja-pc =
    { lib, ... }:
    {
      virtualisation.vmVariantWithDisko = {
        disko.devices.disk.main = {
          imageSize = "48G"; # sparse qcow2
          content.partitions.root.content.subvolumes."@swap".swap.swapfile.size = lib.mkForce "10G";
        };
        virtualisation = {
          memorySize = 8192;
          cores = 6;
          # A 3D-capable virtual GPU (virgl, rendered by the host's GPU). The
          # default plain VGA has no GPU at all, so Umbriel can't start (blank
          # screen) and Neomacs can't render.
          qemu.options = [
            "-vga none"
            "-device virtio-vga-gl"
            "-display gtk,gl=on"
          ];
        };
      };
    };
}
