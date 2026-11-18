{
  hosts.omega.nixos =
    { inventory, ... }:
    let
      inherit (inventory) domain;
    in
    {
      # Dashboard pessoal e portal central de serviços (Glance)
      services.glance = {
        enable = true;
        settings = {
          server = {
            host = "127.0.0.1";
            port = 8091;
          };

          pages = [
            {
              name = "Infra & Dev";
              columns = [
                {
                  size = "small";
                  widgets = [
                    {
                      type = "clock";
                      hour-format = "24h";
                      timezones = [
                        {
                          timezone = "America/Bahia";
                          label = "Bahia";
                        }
                        {
                          timezone = "UTC";
                          label = "UTC";
                        }
                      ];
                    }
                    {
                      type = "calendar";
                      first-day-of-week = "sunday";
                    }
                  ];
                }
                {
                  size = "full";
                  widgets = [
                    {
                      type = "search";
                      search-engine = "https://searxng.${domain}/search?q={QUERY}";
                      autofocus = true;
                    }
                    {
                      type = "monitor";
                      title = "Serviços ${domain}";
                      cache = "1m";
                      sites = [
                        {
                          title = "Vaultwarden";
                          url = "https://vault.${domain}/alive";
                          check-url = "https://vault.${domain}/alive";
                          icon = "si:bitwarden";
                        }
                        {
                          title = "Pocket ID";
                          url = "https://auth.${domain}";
                          check-url = "https://auth.${domain}";
                          icon = "si:openid";
                        }
                        {
                          title = "Forgejo";
                          url = "https://git.${domain}";
                          check-url = "https://git.${domain}/api/healthz";
                          icon = "si:forgejo";
                        }
                        {
                          title = "SearXNG";
                          url = "https://searxng.${domain}";
                          check-url = "https://searxng.${domain}/healthz";
                          icon = "si:searxng";
                        }
                        {
                          title = "Gatus";
                          url = "https://status.${domain}";
                          icon = "si:statuspage";
                        }
                        {
                          title = "Beszel";
                          url = "https://metrics.${domain}";
                          check-url = "https://metrics.${domain}/api/health";
                          icon = "si:grafana";
                        }
                        {
                          title = "ntfy";
                          url = "https://ntfy.${domain}";
                          check-url = "https://ntfy.${domain}/v1/health";
                          icon = "si:ntfy";
                        }
                        {
                          title = "NetBird";
                          url = "https://netbird.${domain}";
                          icon = "si:wireguard";
                        }
                        {
                          title = "Technitium DNS";
                          url = "https://dns.${domain}";
                          icon = "si:adguard";
                        }
                        {
                          title = "Miniflux";
                          url = "https://rss.${domain}";
                          check-url = "https://rss.${domain}/healthcheck";
                          icon = "si:rss";
                        }
                        {
                          title = "Karakeep";
                          url = "https://links.${domain}";
                          icon = "si:bookmark";
                        }
                        {
                          title = "Immich";
                          url = "https://photos.${domain}";
                          icon = "si:immich";
                        }
                      ];
                    }
                    {
                      type = "releases";
                      title = "Releases Nix & Wayland";
                      cache = "6h";
                      repositories = [
                        "NixOS/nixpkgs"
                        "hyprwm/Hyprland"
                        "YaLTeR/niri"
                        "zed-industries/zed"
                        "ggml-org/llama.cpp"
                      ];
                    }
                  ];
                }
              ];
            }
          ];
        };
      };
    };
}
