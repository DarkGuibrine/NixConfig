{
  config,
  inputs,
  lib,
  ...
}:
let
  inherit (config) inventory;

  # Chaves públicas organizadas por provedor
  cacheKeys = {
    "cache.nixos.org" = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=";
    "nix-community.cachix.org" =
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=";
    "harmonia-alfa" = "cache.alfa.internal:2BqbbpXC4W+ZQEe5h5rIIk/6ef/zHgJRuX1HjXDNetc=";
    "harmonia-omega" = "cache.omega.internal:U2LpUOcacKQYMCC9O/tMhl84lebqCTaX5g1kKeP7mJg=";
    "chaotic" = inputs.chaotic.nixConfig."extra-trusted-public-keys" or [ ];
    "niri-nix.cachix.org" = "niri-nix.cachix.org-1:SvFtqpDcf7Sm1SMJdby1/+Y+6f3Yt3/3PMcSTKPJNJ0=";
    "noctalia.cachix.org" = "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=";
    "umbriel.cachix.org" = "umbriel.cachix.org-1:JfNq/2yg2S6D6z4Z2dVSZrZlDPQTKtexB6GAVLD98nw=";
    "aagl" = inputs.aagl.nixConfig."extra-trusted-public-keys" or [ ];
    "zen-browser.cachix.org" = "zen-browser.cachix.org-1:2/Hu8hpvyIC0twnuq02kMQjeWAmhE8upbPn2+nP2jyQ=";
  };

  # Substituters organizados por provedor
  cacheSubstituters = {
    "cache.nixos.org" = "https://cache.nixos.org/";
    "nix-community.cachix.org" = "https://nix-community.cachix.org";
    "harmonia-alfa" = "http://${inventory.netbirdIps.alfa}:5000?priority=30";
    "harmonia-omega" = "http://${inventory.netbirdIps.omega}:5000?priority=30";
    "chaotic" = inputs.chaotic.nixConfig."extra-substituters" or [ ];
    "niri-nix.cachix.org" = "https://niri-nix.cachix.org";
    "noctalia.cachix.org" = "https://noctalia.cachix.org";
    "umbriel.cachix.org" = "https://umbriel.cachix.org";
    "aagl" = inputs.aagl.nixConfig."extra-substituters" or [ ];
    "zen-browser.cachix.org" = "https://zen-browser.cachix.org";
  };

  mkCacheSettings = providers: {
    substituters = lib.flatten (map (p: cacheSubstituters.${p}) providers);
    trusted-public-keys = lib.flatten (map (p: cacheKeys.${p}) providers);
  };

  coreProviders = [
    "cache.nixos.org"
    "nix-community.cachix.org"
    # Desativados enquanto o Harmonia estiver desligado no Alfa e no omega
    # "harmonia-alfa"
    # "harmonia-omega"
  ];

  # Inclui apenas os caches dos compositores/shells realmente ativos em `config.desktop`,
  # evitando round-trips HTTP desnecessários em cada cache miss durante rebuilds.
  desktopProviders = [
    "chaotic"
    "aagl"
    "zen-browser.cachix.org"
  ]
  ++ lib.optional (config.desktop == "niri") "niri-nix.cachix.org"
  ++ lib.optional (config.desktop == "umbriel") "umbriel.cachix.org"
  ++ lib.optional (builtins.elem config.desktop [
    "umbriel"
    "hyprland"
    "niri"
    "mango"
  ]) "noctalia.cachix.org";
in
{
  # Todos os hosts recebem automaticamente os caches essenciais multi-arquitetura
  common.nixos.nix.settings = mkCacheSettings coreProviders;

  # Hosts com o role `desktop` adicionam os caches gráficos/Chaotic ativos
  roles.desktop.nixos.nix.settings = mkCacheSettings desktopProviders;
}
