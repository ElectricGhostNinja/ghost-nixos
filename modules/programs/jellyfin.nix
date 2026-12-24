# Jellyfin media server (web UI on :8096).
{
  flake.modules.nixos.jellyfin =
    { pkgs, ... }:
    let
      # Abyss theme's Spotlight add-on. Its setup.sh edits jellyfin-web in place,
      # which the read-only store forbids, so patch a copy instead.
      # The theme CSS itself is set in Dashboard > Branding > Custom CSS.
      abyss = pkgs.fetchFromGitHub {
        owner = "AumGupta";
        repo = "abyss-jellyfin";
        rev = "bd6362a08a4a67c07cee1c2de91764549fc12d28";
        hash = "sha256-p01PrqH2Ex9JwCY6L2cMI1i1GMwrcSCqkjo00MJgH00=";
      };

      jellyfin-web-abyss = pkgs.runCommand "jellyfin-web-abyss" { } ''
        cp -r ${pkgs.jellyfin-web}/share/jellyfin-web $out
        chmod -R u+w $out
        mkdir -p $out/ui
        cp ${abyss}/scripts/spotlight/spotlight{.html,.css,-loader.js} $out/ui/
        substituteInPlace $out/index.html --replace-fail '</body>' \
          '<script src="ui/spotlight-loader.js" data-abyss-spotlight></script></body>'
      '';

      # Only the wrapper's --webdir changes, so Jellyfin isn't recompiled.
      jellyfin-abyss = pkgs.runCommand "jellyfin-abyss" { meta.mainProgram = "jellyfin"; } ''
        mkdir -p $out/bin
        substitute ${pkgs.jellyfin}/bin/jellyfin $out/bin/jellyfin \
          --replace-fail ${pkgs.jellyfin-web}/share/jellyfin-web ${jellyfin-web-abyss}
        chmod +x $out/bin/jellyfin
      '';
    in
    {
      services.jellyfin = {
        enable = true;
        package = jellyfin-abyss;
        openFirewall = true;
      };

      environment.systemPackages = with pkgs; [
        jellyfin-ffmpeg
        jellyfin-mpv-shim
      ];
    };
}
