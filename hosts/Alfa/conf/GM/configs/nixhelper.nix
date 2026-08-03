{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  programs = {
    ## nix-ld
    nix-ld = {
      enable = true;
      libraries = with pkgs; [ ];
    };
    ## nh
    nh = {
      enable = true;
      clean.enable = true;
      clean.extraArgs = "--keep-since 8d --keep 7";
      flake = "/etc/nixos"; # sets NH_OS_FLAKE variable for you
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

      ## Ativaçao flakes
      flake-registry = "";
      experimental-features = [
        "nix-command"
        "flakes"
      ];

      ## cache
      substituters = [
        "https://cache.nixos.org/"
        #"https://cache.garnix.io"
        "https://niri.cachix.org/" # niri
        "https://noctalia.cachix.org" # noctalia
        #"https://darkguibrine.cachix.org" # meu cache
        "https://cache.saumon.network/proxmox-nixos" # proxmox-nixos
      ];
      trusted-public-keys = [
        #"cache.garnix.io:CTFPyKSLcx5RMJKfLo5EEPUObbA78b0YQ2DTCJXqr9g="
        "niri.cachix.org-1:Wv0OmO7PsuocRKzfDoJ3mulSl7Z6oezYhGhR+3W2964=" # niri
        "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=" # noctalia
        #"darkguibrine.cachix.org-1:f3ki2lXiMxyHE83/9bn63nAky0+TF4fu/v3phqIqFMg=" # meu cache
        "proxmox-nixos:D9RYSWpQQC/msZUWphOY2I5RLH5Dd6yQcaHIuug7dWM=" # proxmox-nixos
      ];
    };

    ## Lix
    package = pkgs.lixPackageSets.latest.lix;

    ## Otimização do store fora do horário de build (evita lock contention)
    optimise = {
      automatic = true;
      dates = [ "03:45" ];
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

  services.printing.enable = false;
  services = {
    flatpak = {
      enable = true;
    };
  };

  nixpkgs.config = {
    allowUnfree = true;
    problems.handlers = {
      cups.broken = "warn";
    };
  };

}
