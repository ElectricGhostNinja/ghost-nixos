# Jellyfin media server (web UI on :8096).
{
  flake.modules.nixos.jellyfin =
    { pkgs, ... }:
    {
      services.jellyfin = {
        enable = true;
        openFirewall = true;
      };

      environment.systemPackages = with pkgs; [
        jellyfin-ffmpeg
        jellyfin-mpv-shim
      ];
    };
}
