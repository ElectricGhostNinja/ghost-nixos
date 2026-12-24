# KDE Plasma 6 on Wayland with the Plasma Login Manager (same as your CachyOS setup).
{
  flake.modules.nixos.plasma =
    { pkgs, ... }:
    {
      services.desktopManager.plasma6.enable = true;
      services.displayManager.plasma-login-manager.enable = true;

      services.power-profiles-daemon.enable = true;
      programs.kdeconnect.enable = true; # also opens its firewall ports
      programs.dconf.enable = true; # GTK app settings
      services.flatpak.enable = true;

      environment.systemPackages =
        (with pkgs.kdePackages; [
          kate
          kcalc
          ark
          filelight
          partitionmanager
          kdialog
          kwalletmanager
          kio-admin
          kdeplasma-addons
          kinfocenter
          gwenview
          spectacle
        ])
        ++ (with pkgs; [
          wl-clipboard
          gnome-disk-utility
          # Desktop look: Gruvbox colors (color scheme lives in
          # ~/.local/share/color-schemes), Tokyo Night icons, Dracula window
          # decorations, Gruvbox cursors.
          (tokyonight-gtk-theme.override { iconVariants = [ "Dark" ]; }) # icon theme "Tokyonight-Dark"
          dracula-theme # window decoration "Dracula" (Aurorae)
          capitaine-cursors-themed # cursor theme "Capitaine Cursors (Gruvbox)"
        ]);
    };
}
