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
