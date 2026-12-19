{
  flake.modules.nixos.nix = {
    nix.settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      auto-optimise-store = true;
      trusted-users = [
        "root"
        "@wheel"
      ];
      # Prebuilt Neomacs + its WPE WebKit (what --accept-flake-config enables).
      extra-substituters = [
        "https://eval-exec.cachix.org"
        "https://nix-wpe-webkit.cachix.org"
      ];
      extra-trusted-public-keys = [
        "eval-exec.cachix.org-1:xvopUI7X7+Vt1gaSsWJ0PQFPP66vs8v5iIaz6boxf64="
        "nix-wpe-webkit.cachix.org-1:ItCjHkz1Y5QcwqI9cTGNWHzcox4EqcXqKvOygxpwYHE="
      ];
    };

    nixpkgs.config.allowUnfree = true;

    # `nh os switch` / `nh os boot` — nicer nixos-rebuild with diffs.
    # Also handles garbage collection.
    programs.nh = {
      enable = true;
      clean = {
        enable = true;
        extraArgs = "--keep-since 14d --keep 10";
      };
    };

    # Run unpatched prebuilt binaries (language servers, game launchers, etc.).
    programs.nix-ld.enable = true;
  };
}
