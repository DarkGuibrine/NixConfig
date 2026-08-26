{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{
  ## Nix / nh
  nix = {
    package = pkgs.lixPackageSets.latest.lix;
    optimise.automatic = true;
    optimise.dates = [ "03:45" ];

    settings = {
      cores = 0;
      max-jobs = "auto";
      extra-sandbox-paths = [ "/var/cache/ccache" ];
      extra-experimental-features = "flake-self-attrs";

      ## cache
      substituters = [
        "https://cache.nixos.org/"
        "https://niri-nix.cachix.org"
      ];
      trusted-public-keys = [
        "niri-nix.cachix.org-1:SvFtqpDcf7Sm1SMJdby1/+Y+6f3Yt3/3PMcSTKPJNJ0="
      ];
    };

    nixPath = lib.mapAttrsToList (key: _: "${key}=flake:${key}") config.nix.registry;
    registry = lib.mapAttrs (_: value: { flake = value; }) (
      lib.filterAttrs (_: value: lib.isType "flake" value) inputs
    );
  };

  nixpkgs.config.allowUnfree = true;

  programs.nh = {
    enable = true;
    clean.enable = true;
    clean.extraArgs = "--keep-since 8d --keep 7";
    flake = "/etc/nixos";
  };

  programs = {
    ## nix-ld
    nix-ld = {
      enable = true;
      libraries = with pkgs; [ ];
    };
    ## appimage
    appimage = {
      enable = true;
      binfmt = true;
    };
    ## Cache
    ccache.enable = true;
    ccache.cacheDir = "/var/cache/ccache";
  };

  security.wrappers."bwrap" = {
    source = "${pkgs.bubblewrap}/bin/bwrap";
    capabilities = "cap_sys_admin+ep";
    owner = "root";
    group = "root";
  };

  services.flatpak.enable = true;

  nixpkgs.config.problems.handlers.cups.broken = "warn";
}
