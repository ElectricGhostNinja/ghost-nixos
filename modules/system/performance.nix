# The CachyOS-style tuning you had: ananicy-cpp with CachyOS rules, bpftune.
{
  flake.modules.nixos.performance =
    { pkgs, ... }:
    {
      services.ananicy = {
        enable = true;
        package = pkgs.ananicy-cpp;
        rulesProvider = pkgs.ananicy-rules-cachyos;
      };

      services.bpftune.enable = true;
    };
}
