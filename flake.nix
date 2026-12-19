{
  description = "ElectricGhostNinja's NixOS configuration (dendritic pattern, flake-parts + disko)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    import-tree.url = "github:denful/import-tree";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Neomacs (GPU Emacs in Rust). Pinned to a release tag, and deliberately
    # NOT following our nixpkgs so its Cachix binaries match (no source build).
    neomacs.url = "github:eval-exec/neomacs/v0.0.22";
  };

  # Dendritic: every .nix file under ./modules is a flake-parts module.
  # Files/dirs starting with `_` are ignored by import-tree.
  outputs =
    inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);
}
