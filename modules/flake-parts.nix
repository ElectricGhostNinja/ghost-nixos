# Top-level flake-parts setup.
# `flakeModules.modules` provides the `flake.modules.<class>.<name>` option
# that every other file in this tree contributes to.
{ inputs, ... }:
{
  imports = [ inputs.flake-parts.flakeModules.modules ];

  systems = [ "x86_64-linux" ];

  perSystem =
    { pkgs, ... }:
    {
      # `nix fmt`
      formatter = pkgs.nixfmt-tree;
    };
}
