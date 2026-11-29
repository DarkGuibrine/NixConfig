{
  nixos.omega =
    {
      inventory,
      lib,
      ...
    }:
    let
      inherit (inventory) domain;
      catalog = import ./_catalog.nix {
        inherit domain;
        alfaIp = inventory.netbirdIps.alfa;
      };
      monitorSites = map (
        s:
        {
          inherit (s) title;
          url = s.glanceUrl or "https://${s.subdomain}.${domain}";
          icon = s.glanceIcon;
        }
        // lib.optionalAttrs (s ? healthPath && s.healthPath != "") {
          check-url = "https://${s.subdomain}.${domain}${s.healthPath}";
        }
      ) (lib.filter (s: s.inGlance or false) catalog);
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
                      sites = monitorSites;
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
