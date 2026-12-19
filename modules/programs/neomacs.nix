# Neomacs — GPU-accelerated Emacs rewritten in Rust (github:eval-exec/neomacs).
# Work in progress (~95% GNU Emacs compatible), so it sits alongside GNU Emacs
# rather than replacing it. It reads the same NeoSimple config in
# ~/.config/emacs (see emacs.nix). Run `neomacs`.
#
# Only the neomacs/neomacsclient commands are exposed: the package also ships
# emacs/emacsclient names, which would collide with GNU Emacs. To make Neomacs
# your main Emacs instead, set programs.emacs.package to `neomacs` in emacs.nix.
{ inputs, ... }:
{
  flake.modules.homeManager.neomacs =
    { pkgs, ... }:
    let
      neomacs = inputs.neomacs.packages.${pkgs.stdenv.hostPlatform.system}.default;
    in
    {
      home.packages = [
        (pkgs.runCommand "neomacs-commands" { } ''
          mkdir -p $out/bin
          for b in neomacs neomacsclient; do
            ln -s ${neomacs}/bin/$b $out/bin/$b
          done
          if [ -d ${neomacs}/share/applications ]; then
            mkdir -p $out/share/applications
            for f in ${neomacs}/share/applications/*neomacs*.desktop; do
              [ -e "$f" ] && ln -s "$f" $out/share/applications/
            done
          fi
          for d in icons pixmaps; do
            [ -d ${neomacs}/share/$d ] && ln -s ${neomacs}/share/$d $out/share/$d || true
          done
        '')
      ];
    };
}
