{
  flake.modules.homeManager.git = {
    programs.git = {
      enable = true;
      settings = {
        user.name = "ElectricGhostNinja";
        user.email = "298478957+ElectricGhostNinja@users.noreply.github.com"; # GitHub noreply
        init.defaultBranch = "main";
        pull.rebase = true;
      };
    };
  };

  flake.modules.homeManager.ssh = {
    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;
      matchBlocks."github.com" = {
        hostname = "github.com";
        user = "git";
        identityFile = "~/.ssh/github_key";
        identitiesOnly = true;
      };
    };
  };
}
