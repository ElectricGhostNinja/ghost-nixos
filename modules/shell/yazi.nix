# yazi — terminal file manager. `y` opens it and cds to where you quit.
# The nixpkgs package already bundles its preview helpers (ffmpegthumbnailer,
# poppler, imagemagick, 7zip, jq, fd, rg, fzf, zoxide).
{
  flake.modules.homeManager.yazi = {
    programs.yazi = {
      enable = true;
      enableZshIntegration = true;
      shellWrapperName = "y";
    };
  };
}
