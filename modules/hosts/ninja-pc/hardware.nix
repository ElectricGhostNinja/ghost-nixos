# Hardware specific to Ninja-PC (ASUS ROG STRIX X870E-H, Ryzen 9 9950X,
# Radeon RX 9070 XT + Radeon 610M iGPU, Realtek RTL8126 + RTL8922AE).
# Equivalent of hardware-configuration.nix, minus filesystems (disko does those).
# Compare against `nixos-generate-config --no-filesystems --show-hardware-config`
# from the installer.
{
  flake.modules.nixos.ninja-pc =
    { pkgs, ... }:
    {
    boot.initrd.availableKernelModules = [
      "nvme"
      "xhci_pci"
      "ahci"
      "thunderbolt"
      "usbhid"
      "usb_storage"
      "uas"
      "sd_mod"
    ];
    boot.kernelModules = [ "kvm-amd" ];

    hardware.cpu.amd.updateMicrocode = true;
    hardware.enableRedistributableFirmware = true;

    # Mesa: RADV (Vulkan) + radeonsi (OpenGL, VA-API video decode) for the
    # RX 9070 XT and the 610M iGPU; 64- and 32-bit (Steam / Wine).
    hardware.graphics = {
      enable = true;
      enable32Bit = true;
      extraPackages = [ pkgs.mesa.opencl ]; # OpenCL via Rusticl (CachyOS: opencl-mesa)
    };
    environment.sessionVariables.RUSTICL_ENABLE = "radeonsi";
    hardware.amdgpu.initrd.enable = true; # early KMS for Plymouth

    # Checking tools (CachyOS: mesa-utils, vulkan-tools): glxinfo, vulkaninfo,
    # vainfo, clinfo.
    environment.systemPackages = with pkgs; [
      mesa-demos
      vulkan-tools
      libva-utils
      clinfo
    ];
  };
}
