# Development tooling (per-user via home-manager).
{
  flake.modules.homeManager.dev =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        dotnet-sdk
        lua-language-server
        opencode
        neovim
      ];
    };
}
