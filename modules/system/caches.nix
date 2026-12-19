{
  inputs,
  lib,
  ...
}:
let
  # Catálogo único de caches binários. `urls`/`keys` são listas porque alguns
  # inputs (chaotic, aagl) expõem mais de um substituter. `priority` (menor =
  # preferido) vale tanto para o Nix quanto para o roteamento do ncro.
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
    "niri-nix.cachix.org" = {
      urls = [ "https://niri-nix.cachix.org" ];
      keys = [ "niri-nix.cachix.org-1:SvFtqpDcf7Sm1SMJdby1/+Y+6f3Yt3/3PMcSTKPJNJ0=" ];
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
    # Pacotes do llm-agents (ccusage, git-ai etc.); o flake declara esse cache,
    # mas `accept-flake-config = false` impede o uso automático.
    "cache.numtide.com" = {
      urls = [ "https://cache.numtide.com" ];
      keys = [ "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=" ];
      priority = 30;
    };
  };

  # Substituters/trusted keys do Nix a partir dos provedores habilitados.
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

  stripQuery = url: lib.head (lib.splitString "?" url);

  # Upstreams do ncro derivados dos substituters realmente ativos no host
  # (core + role desktop). O próprio proxy e as querystrings são ignorados.
  ncroUpstreamsFor =
    substituters:
    lib.concatMap
      (
        name:
        map (url: {
          inherit url;
          inherit (cacheProviders.${name}) priority;
          public_keys = cacheProviders.${name}.keys;
        }) cacheProviders.${name}.urls
      )
      (
        lib.filter (
          name: lib.any (url: builtins.elem url (map stripQuery substituters)) cacheProviders.${name}.urls
        ) (lib.attrNames cacheProviders)
      );

  # O `nix/package.nix` upstream deriva `cargoLock.lockFile` do `src` de fileset
  # (`lib.fileset.toSource`), que no Lix só é materializado ao construir. O
  # `nix flake check --no-build` do CI só avalia e o `importCargoLock` lê esse
  # snapshot na avaliação, falhando com "path ... did not exist in the store
  # during evaluation". Ler o lock da árvore do input evita o IFD sem trocar
  # o `src` original do upstream.
  ncroPackageFor =
    pkgs:
    let
      lockFile = "${inputs.ncro.outPath}/Cargo.lock";
      withLock =
        attrs:
        attrs
        // {
          cargoLock = attrs.cargoLock // {
            inherit lockFile;
          };
        };
      rustPlatform = pkgs.rustPlatform // {
        buildRustPackage =
          args:
          pkgs.rustPlatform.buildRustPackage (
            if lib.isFunction args then finalAttrs: withLock (args finalAttrs) else withLock args
          );
      };
    in
    pkgs.callPackage "${inputs.ncro.outPath}/nix/package.nix" { inherit rustPlatform; };

  coreProviders = [
    "cache.nixos.org"
    "nix-community.cachix.org"
  ];

  coreSettings = settingsFor coreProviders;

  # Caches do perfil desktop (gráficos e tooling de IA/dev). Os específicos de
  # compositor ficam em `compositorCaches` e só entram no host que ativa aquela feature.
  desktopProviders = [
    "chaotic"
    "aagl"
    "zen-browser.cachix.org"
    "nix.unom.io"
    "cache.numtide.com"
  ];

  # Substituter próprio de cada compositor: declarado aqui porque este arquivo é
  # o catálogo único de caches do repositório.
  compositorCaches = {
    "desktop-umbriel" = [ "umbriel.cachix.org" ];
    "desktop-niri" = [ "niri-nix.cachix.org" ];
    "desktop-noctalia" = [ "noctalia.cachix.org" ];
  };
in
{
  flake.modules.nixos = {
    # Todos os hosts recebem automaticamente os caches essenciais multi-arquitetura
    caches =
      { config, pkgs, ... }:
      {
        nix.settings = coreSettings // {
          # O proxy fica na frente dos substituters diretos, que continuam na lista
          # como failover caso o daemon pare.
          substituters =
            lib.optional config.services.ncro.enable "http://127.0.0.1:${toString config.services.ncro.port}?priority=1"
            ++ coreSettings.substituters;
        };

        # ncro (Nix Cache Route Optimizer): proxy local que corre os HEADs dos
        # narinfos em paralelo, guarda a rota vencedora em SQLite e encaminha cada
        # requisição para o upstream mais rápido. Não armazena NARs.
        imports = [ inputs.ncro.nixosModules.ncro ];

        services.ncro = {
          enable = lib.mkDefault true;
          # 8080 já é do llama-cpp no Alfa e do Vaultwarden no omega; o ncro
          # precisa de uma porta só dele em loopback (o `server.listen` e o
          # substituter derivam desta opção).
          port = lib.mkDefault 8081;
          package = ncroPackageFor pkgs;
          addUpstreamPublicKeys = false; # as chaves já vêm de `coreSettings`
          settings = {
            server = {
              listen = "127.0.0.1:${toString config.services.ncro.port}";
              cache_priority = 1;
              want_mass_query = true;
            };
            upstreams = ncroUpstreamsFor config.nix.settings.substituters;
            cache = {
              max_entries = 100000;
              ttl = "1h";
              negative_ttl = "10m";
              latency_alpha = 0.3;
              # Padrão 64/8 enfileira os narinfo de um dry-build grande (http-connections = 50)
              # e passa dos 5 s do cliente; misses viravam timeout + retry.
              mass_query = {
                max_concurrent_races = 160;
                per_upstream_max_inflight = 24;
              };
            };
            logging = {
              level = "info";
              format = "json";
              timestamps = false;
            };
            # Último recurso quando todos os upstreams normais falham.
            fallback_cache = {
              enabled = true;
              url = "https://cache.nixos.org";
              public_key = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=";
            };
          };
        };
      };

    # Caches gráficos: ativados nos hosts com a feature `desktop-caches`.
    desktop-caches.nix.settings = settingsFor desktopProviders;

    desktop-umbriel.nix.settings = settingsFor compositorCaches."desktop-umbriel";
    desktop-niri.nix.settings = settingsFor compositorCaches."desktop-niri";
    desktop-noctalia.nix.settings = settingsFor compositorCaches."desktop-noctalia";
  };
}
