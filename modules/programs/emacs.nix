# NeoSimple — your Emacs config (github.com/ElectricGhostNinja/NeoSimple),
# run by Neomacs (neomacs.nix).
#
# The config stays a normal git checkout in ~/.config/emacs rather than a
# read-only store copy: Emacs writes packages and custom.el into it, and
# Noctalia rewrites themes/noctalia-theme.el. Edit/commit/push it there as
# usual; `git -C ~/.config/emacs pull` to update. It is cloned on first
# activation if missing.
#
# Everything NeoSimple needs from outside Emacs lives here or nearby:
#   language servers + toolchains  -> dev.nix
#   JetBrains Mono Nerd Font       -> fonts.nix (icon font self-installs)
#   rg / fd for consult            -> shell/zsh
#   git for magit                  -> below
{
  flake.modules.homeManager.emacs =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      repo = "https://github.com/ElectricGhostNinja/NeoSimple.git";
      dir = "${config.xdg.configHome}/emacs";
    in
    {
      # Prebuilt tree-sitter grammars where Emacs looks by default
      # (~/.config/emacs/tree-sitter, git-ignored by NeoSimple), so treesit-auto
      # never needs to compile one.
      home.file.".config/emacs/tree-sitter".source =
        "${pkgs.emacsPackages.treesit-grammars.with-all-grammars}/lib";

      home.packages = with pkgs; [
        git
        gtk3 # gtk-launch, used by the app launcher to start apps
      ];

      # The app launcher script, run from the checkout so edits apply at once.
      home.file.".local/bin/emacs-launcher".source =
        config.lib.file.mkOutOfStoreSymlink "${dir}/emacs-launcher";

      # Before linkGeneration: the tree-sitter link above would otherwise create
      # ~/.config/emacs first and the clone would be skipped.
      home.activation.cloneNeoSimple = lib.hm.dag.entryBetween [ "linkGeneration" ] [ "writeBoundary" ] ''
        if [ ! -e "${dir}" ]; then
          run ${lib.getExe pkgs.git} clone ${repo} "${dir}" \
            || echo "NeoSimple clone failed (offline?); it will be retried on the next activation" >&2
        fi
      '';
    };
}
