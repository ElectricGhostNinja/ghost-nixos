# The Noctalia desktop family:
#   Umbriel (compositor) + xdg-desktop-portal-umbriel, Noctalia (shell),
#   Luciole (file manager), noctalia-greeter (login screen).
#
# Pick a desktop in the host's imports:
#   [ plasma noctalia ]  -> Plasma Login Manager, choose "Plasma" or "Umbriel" at login
#   [ noctalia ]         -> noctalia-greeter, GNOME Keyring as the Secret Service
#   [ plasma ]           -> Plasma only
{ config, ... }:
let
  inherit (config.flake.modules) homeManager;
in
{
  flake.modules.nixos.noctalia =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      withPlasma = config.services.desktopManager.plasma6.enable;
    in
    {
      programs.umbriel.enable = true; # session, portal, graphics
      programs.noctalia = {
        enable = true;
        recommendedServices.enable = true; # NetworkManager, bluetooth, upower, power profiles
      };
      programs.xwayland.enable = true; # Steam/Wine/older apps under Umbriel

      # Login screen + keyring only when Plasma isn't providing them.
      services.displayManager.noctalia-greeter.enable = !withPlasma;
      services.gnome.gnome-keyring.enable = lib.mkIf (!withPlasma) true;
      security.pam.services.greetd.enableGnomeKeyring = lib.mkIf (!withPlasma) true;

      environment.systemPackages = with pkgs; [
        luciole
        wl-clipboard
      ];

      # Every user of a Noctalia host gets the user-side config below.
      home-manager.sharedModules = [ homeManager.noctalia ];
    };

  flake.modules.homeManager.noctalia =
    { osConfig, ... }:
    {
      # Started by Umbriel's autostart (not a systemd service), so it never
      # pops up inside a Plasma session.
      programs.noctalia = {
        enable = true;
        settings.shell.polkit_agent = true; # Noctalia's own auth prompts
      };

      # Umbriel applies included files first and this file last, so this keeps
      # all packaged defaults and only overrides what's below.
      xdg.configFile."umbriel/config.toml".text = ''
        [include]
        files = [ "${osConfig.programs.umbriel.package}/share/umbriel/config.toml" ]

        [general]
        autostart = [ "noctalia" ]

        [keybinds]
        "Mod+Return" = { action = "spawn ghostty", repeat = false }
      '';
    };
}
