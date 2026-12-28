{
  inputs,
  lib,
  ...
}:
let
  # Catálogo único de caches binários. `urls`/`keys` são listas porque alguns
  # inputs (chaotic, aagl) expõem mais de um substituter. `priority` (menor = preferido).
  cacheProviders = {
    "cache.nixos.org" = {
      urls = [ "https://cache.nixos.org/" ];
      keys = [ "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=" ];
      priority = 10;
    };
    "nix-community.cachix.org" = {
      urls = [ "https://nix-community.cachix.org" ];
      keys = [ "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=" ];
      priority = 20;
    };
    "chaotic" = {
      urls = inputs.chaotic.nixConfig."extra-substituters" or [ ];
      keys = inputs.chaotic.nixConfig."extra-trusted-public-keys" or [ ];
      priority = 30;
    };
    "aagl" = {
      urls = inputs.aagl.nixConfig."extra-substituters" or [ ];
      keys = inputs.aagl.nixConfig."extra-trusted-public-keys" or [ ];
      priority = 40;
    };
    "zen-browser.cachix.org" = {
      urls = [ "https://zen-browser.cachix.org" ];
      keys = [ "zen-browser.cachix.org-1:z/QLGrEkiBYF/7zoHX1Hpuv0B26QrmbVBSy9yDD2tSs=" ];
      priority = 40;
    };
    # Host/cliente/console do Punktfunk (só os store paths dele).
    "nix.unom.io" = {
      urls = [ "https://nix.unom.io" ];
      keys = [ "punktfunk-cache-1:yhOJmHxzg6tzXpxSFzlYn6Pc6r0jHprsWqt8MZC654o=" ];
      priority = 40;
    };
    "noctalia.cachix.org" = {
      urls = [ "https://noctalia.cachix.org" ];
      keys = [ "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=" ];
      priority = 40;
    };
    "umbriel.cachix.org" = {
      urls = [ "https://umbriel.cachix.org" ];
      keys = [ "umbriel.cachix.org-1:JfNq/2yg2S6D6z4Z2dVSZrZlDPQTKtexB6GAVLD98nw=" ];
      priority = 40;
    };
  };

  settingsFor =
    providers:
    let
      providerUrls =
        name:
        map (
          url: "${url}?priority=${toString cacheProviders.${name}.priority}"
        ) cacheProviders.${name}.urls;
    in
    {
      substituters = lib.concatMap providerUrls providers;
      trusted-public-keys = lib.concatMap (name: cacheProviders.${name}.keys) providers;
    };

  coreProviders = [
    "cache.nixos.org"
    "nix-community.cachix.org"
  ];

  desktopProviders = [
    "chaotic"
    "aagl"
    "zen-browser.cachix.org"
    "nix.unom.io"
    "noctalia.cachix.org"
    "umbriel.cachix.org"
  ];
in
{
  flake.modules.nixos = {
    caches.nix.settings = settingsFor coreProviders;
    desktop-caches.nix.settings = settingsFor desktopProviders;
  };
}
