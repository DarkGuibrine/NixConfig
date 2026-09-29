# SearXNG nativo (substitui os containers `searxng-core` + `searxng-valkey`).
#
# A configuração em core-config/settings.yml foi portada quase inteira para
# cá. As duas únicas diferenças em relação ao arquivo antigo:
#
#   * `server.port`: 8080 -> 8090. Não é a default do módulo (8888) porque
#     8888 é a porta que o gluetun publica para o proxy HTTP — deixar o SearXNG
#     em 127.0.0.1:8888 e o gluetun em 0.0.0.0:8888 é conflito de bind. Ajuste
#     os dois juntos se mudar.
#   * segredos via $SEARX_SECRET, lidos do environmentFile, em vez de
#     literais no YAML. O nome tem que bater com o do arquivo em
#     /var/lib/omega/secrets/searxng.env, senão o envsubst troca por vazio e
#     o schema do SearXNG rejeita (`secret_key` vira null).
#
# O `redisCreateLocally` sobe um Valkey/Redis local, que é o que o `limiter`
# (anti-bot) exige — no compose isso era o container `searxng-valkey`.
{
  lib,
  config,
  ...
}:

let
  inherit (lib) mkIf;
  cfg = config.selfHost;
  secrets = n: "${cfg.secretsDir}/${n}";
in
{
  config.hosts.omega.nixos = mkIf cfg.enable.searxng {
    services.searx = {
      enable = true;
      domain = "searxng.darkgui.com.br";

      # Backend HTTP próprio; uWSGI + nginx do módulo é desnecessário aqui
      # porque o nginx.nix já faz o proxy.
      configureUwsgi = false;
      configureNginx = false;
      openFirewall = false;

      # Necessário para o limiter (anti-bot).
      redisCreateLocally = true;

      environmentFile = secrets "searxng.env";

      limiterSettings = {
        botdetection = {
          ipv4_prefix = 32;
          ipv6_prefix = 48;
          # O proxy é o nginx, local -> 127.0.0.1 chega como X-Forwarded-For.
          trusted_proxies = [
            "127.0.0.0/8"
            "::1"
          ];
          ip_limit = {
            filter_link_local = false;
            link_token = false;
          };
          ip_lists = {
            block_ip = [ ];
            pass_ip = [ ];
          };
          # `pass_searxng_org` existia no limiter.toml do container (SearXNG
          # mais antigo) e foi REMOVIDO neste schema — deixar ele aqui faz o
          # servico morrer com "key unknown in schema_dict".
        };
      };

      settings = {
        use_default_settings = {
          engines.remove = [
            "ahmia"
            "torch"
          ];
        };

        general = {
          instance_name = "SearXNG — darkgui";
          privacypolicy_url = false;
          donation_url = false;
          contact_url = false;
          enable_metrics = false;
          open_metrics = "";
        };

        brand = {
          docs_url = "https://docs.searxng.org/";
          public_instances = "https://searx.space";
          wiki_url = "https://github.com/searxng/searxng/wiki";
          issue_url = "https://github.com/searxng/searxng/issues";
        };

        search = {
          safe_search = 0;
          autocomplete = "duckduckgo";
          autocomplete_min = 4;
          favicon_resolver = "google";
          default_lang = "auto";
          ban_time_on_fail = 5;
          max_ban_time_on_fail = 120;
          suspended_times = {
            SearxEngineAccessDenied = 180;
            SearxEngineCaptcha = 3600;
            SearxEngineTooManyRequests = 180;
            cf_SearxEngineCaptcha = 1296000;
            cf_SearxEngineAccessDenied = 86400;
            recaptcha_SearxEngineCaptcha = 604800;
          };
          formats = [
            "html"
            "json"
          ];
        };

        server = {
          # 8090 e não 8888: 8888 é o proxy HTTP do gluetun (gluetun.nix).
          port = 8090;
          bind_address = "127.0.0.1";
          base_url = "https://searxng.darkgui.com.br/";
          limiter = true;
          public_instance = false;
          secret_key = "$SEARX_SECRET";
          image_proxy = true;
          http_protocol_version = "1.1";
          method = "GET";
          default_http_headers = {
            X-Content-Type-Options = "nosniff";
            X-Download-Options = "noopen";
            X-Robots-Tag = "noindex, nofollow";
            Referrer-Policy = "no-referrer";
          };
        };

        valkey.url = "valkey://127.0.0.1:6379/0";

        ui = {
          static_path = "";
          templates_path = "";
          query_in_title = false;
          default_theme = "simple";
          center_alignment = false;
          default_locale = "pt-BR";
          theme_args.simple_style = "auto";
          search_on_category_select = true;
          hotkeys = "default";
          url_formatting = "pretty";
        };

        outgoing = {
          # ~70 engines por busca: engine lenta não pode segurar a página.
          request_timeout = 3.0;
          max_request_timeout = 8.0;
          pool_connections = 100;
          enable_http2 = true;
          useragent_suffix = "";
          # Se um dia quiser rotear a saída pelo gluetun:
          # proxies.all:// = [ "http://127.0.0.1:8888" ];
          # extra_proxy_timeout = 10;
        };

        plugins = {
          "searx.plugins.calculator.SXNGPlugin".active = true;
          "searx.plugins.infinite_scroll.SXNGPlugin".active = false;
          "searx.plugins.hash_plugin.SXNGPlugin".active = true;
          "searx.plugins.self_info.SXNGPlugin".active = true;
          "searx.plugins.unit_converter.SXNGPlugin".active = true;
          "searx.plugins.ahmia_filter.SXNGPlugin".active = true;
          "searx.plugins.hostnames.SXNGPlugin".active = true;
          "searx.plugins.time_zone.SXNGPlugin".active = true;
          "searx.plugins.oa_doi_rewrite.SXNGPlugin".active = false;
          "searx.plugins.tor_check.SXNGPlugin".active = false;
          "searx.plugins.tracker_url_remover.SXNGPlugin".active = true;
        };
      };
    };
  };
}
