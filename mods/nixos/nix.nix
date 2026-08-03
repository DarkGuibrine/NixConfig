{ config, lib, ... }:
let
  cfg = config.mods.nix;
in
{
  options.mods.nix = {
    package = lib.mkOption {
      type = lib.types.nullOr lib.types.package;
      default = null;
    };
    allowUnfree = lib.mkEnableOption "allow unfree packages";
    nh = lib.mkEnableOption "nh (nix-helper)";
    optimiseAutomatic = lib.mkEnableOption "automatic store optimisation";
  };
  config = {
    nix.package = lib.mkIf (cfg.package != null) cfg.package;
    nixpkgs.config.allowUnfree = cfg.allowUnfree;
    nix.optimise.automatic = lib.mkIf cfg.optimiseAutomatic true;
    nix.optimise.dates = lib.mkIf cfg.optimiseAutomatic [ "03:45" ];
    programs.nh = lib.mkIf cfg.nh {
      enable = true;
      clean.enable = true;
      clean.extraArgs = "--keep-since 8d --keep 7";
      flake = "/etc/nixos";
    };
  };
}
