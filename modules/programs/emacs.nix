# Emacs (pgtk build for Wayland) + your NeoSimple config.
# The config stays a normal git checkout in ~/.config/emacs because Emacs
# writes packages and custom.el into it; it's cloned on first activation.
{
  flake.modules.homeManager.emacs =
    { lib, pkgs, ... }:
    {
      programs.emacs = {
        enable = true;
        package = pkgs.emacs-pgtk;
      };

      home.activation.cloneNeoSimple = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        if [ ! -e "$HOME/.config/emacs" ]; then
          run ${lib.getExe pkgs.git} clone https://github.com/ElectricGhostNinja/NeoSimple.git "$HOME/.config/emacs" \
            || echo "NeoSimple clone failed (offline?); it will be retried on the next activation" >&2
        fi
      '';
    };
}
