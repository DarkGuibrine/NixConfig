{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{
  ## Nix / nh compartilhados (mods/nixos/nix.nix)
  mods.nix = {
    package = pkgs.lixPackageSets.latest.lix;
    allowUnfree = true;
    nh = true;
    optimiseAutomatic = true;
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

  nix = {
    settings = {
      cores = 0;
      max-jobs = "auto";
      extra-sandbox-paths = [ "/var/cache/ccache" ];

      ## cache
      substituters = [
        "https://cache.nixos.org/"
        "https://niri.cachix.org/"
        "https://noctalia.cachix.org"
        "https://cache.saumon.network/proxmox-nixos"
      ];
      trusted-public-keys = [
        "niri.cachix.org-1:Wv0OmO7PsuocRKzfDoJ3mulSl7Z6oezYhGhR+3W2964="
        "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
        "proxmox-nixos:D9RYSWpQQC/msZUWphOY2I5RLH5Dd6yQcaHIuug7dWM="
      ];
    };

    nixPath = lib.mapAttrsToList (key: _: "${key}=flake:${key}") config.nix.registry;
    registry = lib.mapAttrs (_: value: { flake = value; }) (
      lib.filterAttrs (_: value: lib.isType "flake" value) inputs
    );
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
