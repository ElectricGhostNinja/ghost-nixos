# Apps started at login (XDG autostart, honoured by Plasma and Umbriel).
# Steam and Vesktop themselves are installed system-wide (gaming.nix,
# apps.nix), so these entries call them by name rather than by store path.
# Their own "start on login" toggles are redundant now.
{
  flake.modules.homeManager.autostart =
    { pkgs, ... }:
    let
      steam = pkgs.makeDesktopItem {
        name = "steam";
        desktopName = "Steam";
        exec = "steam";
        icon = "steam";
        startupNotify = false;
      };

      vesktop = pkgs.makeDesktopItem {
        name = "vesktop";
        desktopName = "Vesktop";
        exec = "vesktop --start-minimized";
        icon = "vesktop";
        startupNotify = false;
      };
    in
    {
      xdg.autostart = {
        enable = true;
        entries = [
          "${steam}/share/applications/steam.desktop"
          "${vesktop}/share/applications/vesktop.desktop"
        ];
      };
    };
}
