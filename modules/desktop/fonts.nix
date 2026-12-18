{
  flake.modules.nixos.fonts =
    { pkgs, ... }:
    {
      fonts.packages = with pkgs; [
        noto-fonts
        noto-fonts-cjk-sans
        noto-fonts-color-emoji
        cantarell-fonts
        # oh-my-posh prompt needs a Nerd Font for its glyphs
        nerd-fonts.jetbrains-mono
        nerd-fonts.fira-code
      ];
    };
}
