# Things every machine gets: locale, networking, core services, admin tools.
{
  flake.modules.nixos.base =
    { pkgs, ... }:
    {
      time.timeZone = "America/Los_Angeles";
      i18n.defaultLocale = "en_US.UTF-8";
      console.keyMap = "us";
      services.xserver.xkb.layout = "us";

      networking.networkmanager.enable = true;
      networking.firewall.enable = true;
      services.resolved.enable = true;

      services.avahi = {
        enable = true;
        nssmdns4 = true;
        openFirewall = true;
      };

      services.fwupd.enable = true;
      services.fstrim.enable = true;
      services.locate.enable = true;

      zramSwap = {
        enable = true;
        algorithm = "zstd";
        memoryPercent = 100;
      };
      # zram-friendly VM tuning (same idea as cachyos-settings)
      boot.kernel.sysctl = {
        "vm.swappiness" = 100;
        "vm.page-cluster" = 0;
        "vm.vfs_cache_pressure" = 50;
      };

      environment.systemPackages = with pkgs; [
        git
        curl
        wget
        rsync
        unzip
        p7zip
        pv
        file
        pciutils
        usbutils
        lsscsi
        dmidecode
        smartmontools
        hdparm
        ethtool
        efibootmgr
        btop
        duf
        micro
      ];
    };
}
