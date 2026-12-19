# MEGA cloud sync (MEGAsync desktop client), started at login in both Plasma
# and Umbriel. Account login and sync pairs live in
# ~/.local/share/data/Mega Limited (not managed here); the default sync
# folder is ~/MEGA. Its own "Launch at startup" toggle is redundant now.
{
  flake.modules.homeManager.mega =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.megasync ];

      xdg.autostart = {
        enable = true;
        entries = [ "${pkgs.megasync}/share/applications/megasync.desktop" ];
      };
    };
}
