{
  hosts.omega.nixos =
    { config, ... }:
    {
      sops = {
        secrets."searxng/secret" = {
          owner = "searx";
          group = "searx";
        };

        templates."searxng.env" = {
          content = ''
            SEARX_SECRET=${config.sops.placeholder."searxng/secret"}
            SEARXNG_SECRET=${config.sops.placeholder."searxng/secret"}
          '';
          owner = "searx";
          group = "searx";
        };
      };

      services.searx = {
        enable = true;
        redisCreateLocally = true;
        configureUwsgi = true;
        uwsgiConfig = {
          http = "127.0.0.1:8888";
        };
        environmentFile = config.sops.templates."searxng.env".path;
        settings = {
          use_default_settings.engines.remove = [
            "ahmia"
            "torch"
          ];
          general = {
            instance_name = "SearXNG — darkgui";
            enable_metrics = false;
          };
          search = {
            safe_search = 0;
            autocomplete = "duckduckgo";
            autocomplete_min = 4;
            favicon_resolver = "google";
            default_lang = "auto";
            formats = [
              "html"
              "json"
            ];
          };
          server = {
            port = 8888;
            bind_address = "127.0.0.1";
            base_url = "https://searxng.darkgui.com.br/";
            limiter = true;
            public_instance = false;
            secret_key = "\${SEARXNG_SECRET}";
            image_proxy = true;
            method = "GET";
          };
          ui = {
            query_in_title = false;
            default_theme = "simple";
            default_locale = "pt-BR";
            search_on_category_select = true;
            hotkeys = "default";
            url_formatting = "pretty";
          };
          outgoing = {
            request_timeout = 3.0;
            max_request_timeout = 8.0;
            pool_connections = 100;
            enable_http2 = true;
          };
          plugins = {
            "searx.plugins.calculator.SXNGPlugin".active = true;
            "searx.plugins.hash_plugin.SXNGPlugin".active = true;
            "searx.plugins.self_info.SXNGPlugin".active = true;
            "searx.plugins.unit_converter.SXNGPlugin".active = true;
            "searx.plugins.ahmia_filter.SXNGPlugin".active = true;
            "searx.plugins.hostnames.SXNGPlugin".active = true;
            "searx.plugins.time_zone.SXNGPlugin".active = true;
            "searx.plugins.tracker_url_remover.SXNGPlugin".active = true;
          };
        };
        limiterSettings = {
          botdetection = {
            ipv4_prefix = 32;
            ipv6_prefix = 48;
            trusted_proxies = [
              "127.0.0.0/8"
              "::1"
              "10.0.0.0/8"
              "172.16.0.0/12"
              "192.168.0.0/16"
              "fd00::/8"
            ];
            ip_limit = {
              filter_link_local = false;
              link_token = false;
            };
            pass_searxng_org = true;
          };
        };
        faviconsSettings = {
          cfg_schema = 1;
        };
      };
    };
}
