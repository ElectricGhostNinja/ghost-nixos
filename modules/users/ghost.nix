# The `ghost` user: NixOS account + home-manager profile.
# A host gets this user by importing `nixos.ghost`.
{ config, ... }:
let
  inherit (config.flake.modules) nixos homeManager;
in
{
  flake.modules.nixos.ghost =
    { pkgs, ... }:
    {
      imports = [
        nixos.home-manager
        nixos.zsh
      ];

      # Same UID/GID as on CachyOS (1000:1000) so files on the external ext4
      # drives — e.g. the Steam library, whose top dir is mode 700 — stay yours.
      users.groups.ghost.gid = 1000;
      users.users.ghost = {
        isNormalUser = true;
        uid = 1000;
        group = "ghost";
        description = "Ghost Ninja";
        shell = pkgs.zsh;
        extraGroups = [
          "wheel"
          "networkmanager"
          "video"
          "audio"
          "input"
          "lp"
          "gamemode"
          "uinput"
          "i2c" # monitor brightness via ddcutil
        ];
        # Only used when the account is first created. Change it with `passwd`.
        initialPassword = "changeme";
      };

      home-manager.users.ghost.imports = [ homeManager.ghost ];
    };

  flake.modules.homeManager.ghost = {
    imports = with homeManager; [
      zsh
      yazi
      git
      ssh
      ghostty
      emacs
      neomacs
      mega
      autostart
      mail
      dev
    ];

    home.username = "ghost";
    home.homeDirectory = "/home/ghost";
    home.stateVersion = "26.11";

    xdg.enable = true;
    programs.home-manager.enable = true;
  };
}
