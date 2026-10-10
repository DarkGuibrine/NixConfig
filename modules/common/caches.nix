{ inputs, ... }:
let
  # Cache keys organizados por provedor
  cacheKeys = {
    # Cache oficial do NixOS
    "cache.nixos.org" = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=";

    # Chaotic-Nyx (via input)
    "chaotic" = inputs.chaotic.nixConfig."trusted-public-keys" or [ ];

    # Niri (Wayland compositor)
    "niri-nix.cachix.org" = "niri-nix.cachix.org-1:SvFtqpDcf7Sm1SMJdby1/+Y+6f3Yt3/3PMcSTKPJNJ0=";

    # Unom (Punktfunk)
    "nix.unom.io" = "punktfunk-cache-1:yhOJmHxzg6tzXpxSFzlYn6Pc6r0jHprsWqt8MZC654o=";

    # Noctalia (tema/desktop)
    "noctalia.cachix.org" = "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=";

    # Umbriel (tema/desktop)
    "umbriel.cachix.org" = "umbriel.cachix.org-1:JfNq/2yg2S6D6z4Z2dVSZrZlDPQTKtexB6GAVLD98nw=";

    # AAGL (GTK on Nix)
    "aagl" = inputs.aagl.nixConfig."extra-trusted-public-keys" or [ ];
  };

  # Substituters organizados por provedor
  cacheSubstituters = {
    "cache.nixos.org" = "https://cache.nixos.org/";
    "chaotic" = inputs.chaotic.nixConfig.substituters or [ ];
    "niri-nix.cachix.org" = "https://niri-nix.cachix.org";
    "nix.unom.io" = "https://nix.unom.io";
    "noctalia.cachix.org" = "https://noctalia.cachix.org";
    "umbriel.cachix.org" = "https://umbriel.cachix.org";
    "aagl" = inputs.aagl.nixConfig."extra-substituters" or [ ];
  };

  # Função para achatar listas (remove nulls e achata)
  flatten =
    list:
    builtins.filter (x: x != null) (
      builtins.concatLists (map (x: if builtins.isList x then x else [ x ]) list)
    );
in
{
  hosts.Alfa.nixos = {
    nix.settings = {
      # Substituters principais (ordem importa: primeiro tenta o primeiro)
      substituters = flatten [
        cacheSubstituters."cache.nixos.org"
        cacheSubstituters."chaotic"
        cacheSubstituters."niri-nix.cachix.org"
        cacheSubstituters."nix.unom.io"
        cacheSubstituters."noctalia.cachix.org"
        cacheSubstituters."umbriel.cachix.org"
        cacheSubstituters."aagl"
      ];

      # Chaves públicas confiáveis correspondentes
      trusted-public-keys = flatten [
        cacheKeys."cache.nixos.org"
        cacheKeys."chaotic"
        cacheKeys."niri-nix.cachix.org"
        cacheKeys."nix.unom.io"
        cacheKeys."noctalia.cachix.org"
        cacheKeys."umbriel.cachix.org"
        cacheKeys."aagl"
      ];
    };
  };

  # Omega usa apenas os caches essenciais (sem caches de desktop)
  hosts.omega.nixos = {
    nix.settings = {
      substituters = flatten [
        cacheSubstituters."cache.nixos.org"
        cacheSubstituters."chaotic"
      ];

      trusted-public-keys = flatten [
        cacheKeys."cache.nixos.org"
        cacheKeys."chaotic"
      ];
    };
  };
}
