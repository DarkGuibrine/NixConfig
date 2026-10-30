{ inputs, lib, ... }:
let
  # Cache keys organizados por provedor
  cacheKeys = {
    # Cache oficial do NixOS
    "cache.nixos.org" = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=";

    # Nix-Community
    "nix-community.cachix.org" =
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=";

    # Chaotic-Nyx (via input)
    "chaotic" = inputs.chaotic.nixConfig."extra-trusted-public-keys" or [ ];

    # Niri (Wayland compositor)
    "niri-nix.cachix.org" = "niri-nix.cachix.org-1:SvFtqpDcf7Sm1SMJdby1/+Y+6f3Yt3/3PMcSTKPJNJ0=";

    # Noctalia (tema/desktop)
    "noctalia.cachix.org" = "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=";

    # Umbriel (tema/desktop)
    "umbriel.cachix.org" = "umbriel.cachix.org-1:JfNq/2yg2S6D6z4Z2dVSZrZlDPQTKtexB6GAVLD98nw=";

    # AAGL (GTK on Nix)
    "aagl" = inputs.aagl.nixConfig."extra-trusted-public-keys" or [ ];

    # Zen Browser
    "zen-browser.cachix.org" = "zen-browser.cachix.org-1:2/Hu8hpvyIC0twnuq02kMQjeWAmhE8upbPn2+nP2jyQ=";
  };

  # Substituters organizados por provedor
  cacheSubstituters = {
    "cache.nixos.org" = "https://cache.nixos.org/";
    "nix-community.cachix.org" = "https://nix-community.cachix.org";
    "chaotic" = inputs.chaotic.nixConfig."extra-substituters" or [ ];
    "niri-nix.cachix.org" = "https://niri-nix.cachix.org";
    "noctalia.cachix.org" = "https://noctalia.cachix.org";
    "umbriel.cachix.org" = "https://umbriel.cachix.org";
    "aagl" = inputs.aagl.nixConfig."extra-substituters" or [ ];
    "zen-browser.cachix.org" = "https://zen-browser.cachix.org";
  };
in
{
  hosts.Alfa.nixos = {
    nix.settings = {
      # Substituters principais (ordem importa: primeiro tenta o primeiro)
      substituters = lib.flatten [
        cacheSubstituters."cache.nixos.org"
        cacheSubstituters."nix-community.cachix.org"
        cacheSubstituters."chaotic"
        cacheSubstituters."niri-nix.cachix.org"
        cacheSubstituters."noctalia.cachix.org"
        cacheSubstituters."umbriel.cachix.org"
        cacheSubstituters."aagl"
        cacheSubstituters."zen-browser.cachix.org"
      ];

      # Chaves públicas confiáveis correspondentes
      trusted-public-keys = lib.flatten [
        cacheKeys."cache.nixos.org"
        cacheKeys."nix-community.cachix.org"
        cacheKeys."chaotic"
        cacheKeys."niri-nix.cachix.org"
        cacheKeys."noctalia.cachix.org"
        cacheKeys."umbriel.cachix.org"
        cacheKeys."aagl"
        cacheKeys."zen-browser.cachix.org"
      ];
    };
  };

  # Omega usa apenas os caches essenciais (sem caches de desktop)
  hosts.omega.nixos = {
    nix.settings = {
      substituters = lib.flatten [
        cacheSubstituters."cache.nixos.org"
        cacheSubstituters."nix-community.cachix.org"
        cacheSubstituters."chaotic"
      ];

      trusted-public-keys = lib.flatten [
        cacheKeys."cache.nixos.org"
        cacheKeys."nix-community.cachix.org"
        cacheKeys."chaotic"
      ];
    };
  };
}
