{
  inputs,
  lib,
  ...
}:
let
  ncroPort = 8081;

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

  providerUrls =
    name:
    map (
      url: "${url}?priority=${toString cacheProviders.${name}.priority}"
    ) cacheProviders.${name}.urls;

  providerUpstreams =
    name:
    let
      p = cacheProviders.${name};
      urlCount = builtins.length p.urls;
      keyCount = builtins.length p.keys;
    in
    lib.imap0 (
      i: rawUrl:
      {
        url = lib.removeSuffix "/" rawUrl;
        inherit (p) priority;
      }
      // lib.optionalAttrs (keyCount == urlCount) {
        public_key = builtins.elemAt p.keys i;
      }
      // lib.optionalAttrs (keyCount != urlCount && keyCount == 1) {
        public_key = builtins.head p.keys;
      }
    ) p.urls;

  # O nix/package.nix upstream lê `cargoLock.lockFile = "${finalAttrs.src}/Cargo.lock"`,
  # onde `src` vem de `lib.fileset.toSource` — no Lix isso falha durante avaliação pura
  # (`nix flake check --no-build`). Apontar apenas `lockFile` para o Cargo.lock do input
  # preserva o `src` filtrado e evita IFD.
  ncroPackageFor =
    pkgs:
    let
      rustPlatform = pkgs.rustPlatform // {
        buildRustPackage =
          fnOrAttrs:
          pkgs.rustPlatform.buildRustPackage (
            finalAttrs:
            let
              attrs = if builtins.isFunction fnOrAttrs then fnOrAttrs finalAttrs else fnOrAttrs;
            in
            attrs
            // {
              cargoLock = (attrs.cargoLock or { }) // {
                lockFile = "${inputs.ncro.outPath}/Cargo.lock";
              };
            }
          );
      };
    in
    pkgs.callPackage "${inputs.ncro}/nix/package.nix" { inherit rustPlatform; };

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
    caches =
      { config, pkgs, ... }:
      let
        activeProviders = lib.sort (a: b: cacheProviders.${a}.priority < cacheProviders.${b}.priority) (
          lib.unique config.caches.providers
        );
      in
      {
        imports = [ inputs.ncro.nixosModules.default ];

        options.caches.providers = lib.mkOption {
          type = lib.types.listOf (lib.types.enum (builtins.attrNames cacheProviders));
          default = [ ];
          description = "Provedores de cache binário ativos neste host (alimentam o ncro e o fallback direto do Lix).";
        };

        config = {
          caches.providers = coreProviders;

          nix.settings = {
            substituters = [
              "http://127.0.0.1:${toString ncroPort}?priority=1"
            ]
            ++ lib.concatMap providerUrls activeProviders;
            trusted-public-keys = lib.concatMap (name: cacheProviders.${name}.keys) activeProviders;
          };

          services.ncro = {
            enable = true;
            package = ncroPackageFor pkgs;
            port = ncroPort;
            addUpstreamPublicKeys = false;
            settings = {
              server = {
                listen = "127.0.0.1:${toString ncroPort}";
                cache_priority = 1;
                want_mass_query = true;
                read_timeout = "30s";
                write_timeout = "300s";
              };
              logging.timestamps = false;
              cache = {
                db_path = "/var/lib/ncro/routes.db";
                max_entries = 100000;
                ttl = "6h";
                negative_ttl = "5m";
                latency_alpha = 0.25;
                mass_query = {
                  max_concurrent_races = 96;
                  per_upstream_max_inflight = 12;
                  in_memory_negative_ttl = "10s";
                  upstream_cooldown = "10s";
                };
              };
              fallback_cache = {
                enabled = true;
                url = lib.removeSuffix "/" (builtins.head cacheProviders."cache.nixos.org".urls);
                public_key = builtins.head cacheProviders."cache.nixos.org".keys;
              };
              upstreams = lib.concatMap providerUpstreams activeProviders;
            };
          };
        };
      };

    desktop-caches.caches.providers = desktopProviders;
  };
}
