{
  flake.modules.nixos.gaming =
    { pkgs, ... }:
    {
      programs.steam = {
        enable = true;
        remotePlay.openFirewall = true;
        localNetworkGameTransfers.openFirewall = true;
        gamescopeSession.enable = true;
        extraCompatPackages = [ pkgs.proton-ge-bin ];
      };

      programs.gamescope = {
        enable = true;
        capSysNice = true;
      };

      programs.gamemode.enable = true;

      # AntiMicroX emulates keyboard/mouse through uinput.
      hardware.uinput.enable = true;

      environment.systemPackages = with pkgs; [
        mangohud
        lutris
        heroic # GOG / Epic / Amazon
        wineWow64Packages.stable
        winetricks
        protonplus
        antimicrox
        wowup-cf
      ];
    };
}
