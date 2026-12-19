{
  flake.modules.homeManager.ghostty = {
    programs.ghostty = {
      enable = true;
      enableZshIntegration = true;
      settings = {
        command = "zsh -l";
        theme = "Gruvbox Dark";
        window-width = 115;
        window-height = 30;
      };
    };
  };
}
