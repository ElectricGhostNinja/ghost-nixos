# Desktop applications (system-wide).
{
  flake.modules.nixos.apps =
    { pkgs, ... }:
    {
      programs.firefox.enable = true;

      # Keeps browser profiles in RAM (you had psd enabled).
      services.psd.enable = true;

      environment.systemPackages = with pkgs; [
        vesktop
        qbittorrent
        haruna
        mpv
        vlc
        meld
        alacritty
        nemo-with-extensions
      ];
    };
}
