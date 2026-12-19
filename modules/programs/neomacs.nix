# Neomacs — GPU-accelerated Emacs rewritten in Rust (github:eval-exec/neomacs),
# your Emacs (replaces GNU Emacs). Runs the NeoSimple config (see emacs.nix).
# The package also answers to emacs/emacsclient, so tools and scripts that
# call those (the app launcher, EDITOR-style hooks) get Neomacs.
# Prebuilt via the Cachix caches in modules/system/nix.nix.
{ inputs, ... }:
{
  flake.modules.homeManager.neomacs =
    { pkgs, ... }:
    {
      home.packages = [ inputs.neomacs.packages.${pkgs.stdenv.hostPlatform.system}.default ];
    };
}
