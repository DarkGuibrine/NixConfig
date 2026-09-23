{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{
  ## Nix — base (package, nh, nix-ld, allowUnfree) em modules/common.
  ## Aqui só deltas do Alfa.
  nix = {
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
        "https://nix.unom.io"
      ];
      trusted-public-keys = [
        "niri-nix.cachix.org-1:SvFtqpDcf7Sm1SMJdby1/+Y+6f3Yt3/3PMcSTKPJNJ0="
        "punktfunk-cache-1:yhOJmHxzg6tzXpxSFzlYn6Pc6r0jHprsWqt8MZC654o="
      ];
    };

    nixPath = lib.mapAttrsToList (key: _: "${key}=flake:${key}") config.nix.registry;
    # Só nixpkgs/home-manager no registry (evita expor aagl/millennium/etc).
    registry = {
      nixpkgs.flake = inputs.nixpkgs;
      home-manager.flake = inputs.home-manager;
    };
  };
  programs = {
    ## appimage
    appimage = {
      enable = true;
      binfmt = true;
    };
    ## Cache
    ccache.enable = true;
    ccache.cacheDir = "/var/cache/ccache";
  };

  # bwrap com cap_sys_admin removido (superfície excessiva).
  # Flatpak/AppImage já funcionam com userns (kernel.unprivileged_userns_clone=1).

  services.flatpak.enable = true;

  nixpkgs.config.problems.handlers.cups.broken = "warn";
}
