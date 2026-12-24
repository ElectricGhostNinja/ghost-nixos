# The Noctalia desktop family:
#   Umbriel (compositor) + xdg-desktop-portal-umbriel, Noctalia (shell),
#   Luciole (file manager), noctalia-greeter (login screen).
#
# Pick a desktop in the host's imports:
#   [ plasma noctalia ]  -> Plasma Login Manager, choose "Plasma" or "Umbriel" at login
#   [ noctalia ]         -> noctalia-greeter, GNOME Keyring as the Secret Service
#   [ plasma ]           -> Plasma only
#
# Feature coverage (Noctalia v5.8 docs): lock screen uses PAM `login` (always
# present); night light needs wlr-gamma-control (Umbriel has it); XDG autostart
# runs via umbriel-session.target; KWallet still unlocks in Umbriel when logging
# in from the Plasma Login Manager (pam_kwallet_init isn't KDE-only).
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
      normalUsers = lib.attrNames (lib.filterAttrs (_: u: u.isNormalUser) config.users.users);
    in
    {
      programs.umbriel.enable = true; # session, portal, graphics
      programs.noctalia = {
        enable = true;
        recommendedServices.enable = true; # NetworkManager, bluetooth, upower, power profiles
      };
      programs.xwayland.enable = true; # Steam/Wine/older apps under Umbriel

      # Login screen + keyring only when Plasma isn't providing them.
      services.displayManager.noctalia-greeter = lib.mkIf (!withPlasma) {
        enable = true;
        # Let Noctalia copy its look (wallpaper, colors) to the greeter without a password prompt
        passwordlessSyncUsers = normalUsers;
      };
      services.gnome.gnome-keyring.enable = lib.mkIf (!withPlasma) true;
      security.pam.services.greetd.enableGnomeKeyring = lib.mkIf (!withPlasma) true;

      # Brightness of external monitors over DDC/CI (desktops have no backlight).
      # Users need the `i2c` group (see users/).
      hardware.i2c.enable = true;

      # Official "Screen Recorder" plugin backend (needs a capability wrapper).
      programs.gpu-screen-recorder.enable = true;

      environment.systemPackages = with pkgs; [
        luciole # file manager (themed live by Noctalia's luciole template)
        wl-clipboard
        ddcutil
        slurp # region selection for the screen recorder plugin
        # GTK / Qt theming targets for Noctalia's gtk + qt templates
        adw-gtk3
        nwg-look
        qt6Packages.qt6ct
      ];

      # Every user of a Noctalia host gets the user-side config below.
      home-manager.sharedModules = [ homeManager.noctalia ];
    };

  flake.modules.homeManager.noctalia =
    { config, osConfig, ... }:
    let
      withPlasma = osConfig.services.desktopManager.plasma6.enable;
    in
    {
      # Started by Umbriel's autostart (not a systemd service), so it never
      # pops up inside a Plasma session. Settings changed in Noctalia's own
      # Settings window are saved separately and override these.
      programs.noctalia = {
        enable = true;
        settings = {
          shell.polkit_agent = true; # Noctalia's own auth prompts
          brightness.enable_ddcutil = true;
          theme.templates = {
            enable_builtin_templates = true;
            # Session-local / app-local themes only. gtk, qt, kde and ghostty also
            # restyle Plasma (shared settings), so turn those on in
            # Settings → Templates if you want them.
            builtin_ids = [
              "umbriel"
              "luciole"
              "btop"
              "emacs" # rewrites ~/.config/emacs/themes/noctalia-theme.el (NeoSimple loads it)
            ];
          };
        };
      };

      # Umbriel applies included files first and this file last: packaged
      # defaults, then Noctalia's generated colors, then the overrides below
      # (Noctalia's recommended Umbriel settings + keybinds).
      xdg.configFile."umbriel/config.toml".text = ''
        [include]
        files = [ "${osConfig.programs.umbriel.package}/share/umbriel/config.toml" ]

        # Written by Noctalia's umbriel template (this file is read-only, so
        # Noctalia can't add the include itself)
        [include.optional]
        files = [ "~/.config/umbriel/noctalia.toml" ]

        [general]
        autostart = [ "noctalia" ]

        [environment]
        # Qt look inside Umbriel only (Plasma keeps its own)
        QT_QPA_PLATFORMTHEME = "${if withPlasma then "kde" else "qt6ct"}"
        ELECTRON_OZONE_PLATFORM_HINT = "auto"

        [appearance]
        prefer_no_csd = true
        border_width = 2
        corner_radius = 10

        [appearance.blur]
        enabled = true
        optimized = true
        passes = 2
        radius = 3
        noise = 0.02
        brightness = 0.9
        contrast = 0.9
        saturation = 1.1

        # (Floating rule for Noctalia's settings window already comes from the
        # packaged config, in Umbriel 1.1 syntax.)
        [[window_rule]]
        blur = true
        blur_optimized = true

        # NeoSimple's app launcher (emacs-launcher): a small floating picker.
        [[window_rule]]
        match.title = "^Emacs Launcher$"
        default_floating = true

        # Workspace 2 = gaming: Steam, its games, Gamescope, Heroic, and Battle.net
        # (a non-Steam shortcut, so it shows up as steam_app_<id> too).
        [[window_rule]]
        match.app_id = "^(steam|steam_app_[0-9]+|gamescope|heroic|com[.]heroicgameslauncher[.]hgl)$"
        default_workspace = 2

        [[layer_rule]]
        match.namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd)$"
        blur = true
        blur_ignore_alpha = 0.6
        blur_optimized = false

        [keybinds]
        "Mod+Return" = { action = "spawn ghostty", repeat = false }
        "Mod+E" = "spawn luciole"
        "Mod+D" = "spawn ${config.home.homeDirectory}/.local/bin/emacs-launcher"
        # App launchers: browser, editor, file manager
        "Mod+B" = { action = "spawn firefox", repeat = false }
        "Mod+T" = { action = "spawn emacs", repeat = false }
        "Mod+F" = { action = "spawn luciole", repeat = false }
        # Mod+T / Mod+F were floating / fullscreen in the packaged defaults; moved here
        "Mod+V" = { action = "window-toggle-floating", repeat = false }
        "Mod+Shift+F" = { action = "window-toggle-fullscreen", repeat = false }
        "Mod+Space" = "spawn noctalia msg panel-toggle launcher"
        "Mod+S" = "spawn noctalia msg panel-toggle control-center"
        "Mod+Comma" = "spawn noctalia msg settings-toggle"
        "Alt+Tab" = "spawn noctalia msg window-switcher hold"
        "Alt+Shift+Tab" = "spawn noctalia msg window-switcher hold reverse"
        "Mod+Shift+A" = "spawn noctalia msg screenshot-annotate"
        "Mod+Ctrl+A" = "spawn noctalia msg annotate"
        "XF86AudioRaiseVolume" = "spawn noctalia msg volume-up"
        "XF86AudioLowerVolume" = "spawn noctalia msg volume-down"
        "XF86AudioMute" = "spawn noctalia msg volume-mute"
        "XF86MonBrightnessUp" = "spawn noctalia msg brightness-up"
        "XF86MonBrightnessDown" = "spawn noctalia msg brightness-down"
      '';
    };
}
