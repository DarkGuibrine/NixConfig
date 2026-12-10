# Hub de observabilidade no omega: VictoriaMetrics, VictoriaLogs e Grafana.
{ config, ... }:
let
  inherit (config) inventory;
in
{
  flake.modules.nixos.omega =
    { pkgs, ... }:
    let
      inherit (inventory) domain;
      alfaIp = inventory.netbirdIps.alfa;
    in
    {
      observability = {
        exporters = {
          postgres = true;
          mysqld = true;
        };

        alloy.extraLogs = ''
          local.file_match "traefik_access" {
            path_targets = [{ "__path__" = "/var/log/traefik/access.log" }]
          }

          loki.source.file "traefik_access" {
            targets    = local.file_match.traefik_access.targets
            labels     = {
              host = "omega",
              job  = "traefik",
            }
            forward_to = [loki.write.victorialogs.receiver]
          }
        '';
      };

      services = {
        victoriametrics = {
          enable = true;
          listenAddress = "127.0.0.1:8428";
          retentionPeriod = "30d";
          prometheusConfig = {
            global.scrape_interval = "30s";
            scrape_configs = [
              {
                job_name = "victoriametrics";
                static_configs = [ { targets = [ "127.0.0.1:8428" ]; } ];
              }
              {
                job_name = "victorialogs";
                static_configs = [ { targets = [ "127.0.0.1:9428" ]; } ];
              }
              {
                job_name = "traefik";
                static_configs = [ { targets = [ "127.0.0.1:8082" ]; } ];
              }
              {
                job_name = "crowdsec";
                static_configs = [ { targets = [ "127.0.0.1:6060" ]; } ];
              }
              {
                job_name = "gatus";
                static_configs = [ { targets = [ "127.0.0.1:3001" ]; } ];
              }
              {
                job_name = "forgejo";
                static_configs = [ { targets = [ "127.0.0.1:3000" ]; } ];
              }
              {
                job_name = "miniflux";
                static_configs = [ { targets = [ "127.0.0.1:8092" ]; } ];
              }
              {
                job_name = "ntfy";
                static_configs = [ { targets = [ "127.0.0.1:9095" ]; } ];
              }
              {
                job_name = "postgres";
                static_configs = [ { targets = [ "127.0.0.1:9187" ]; } ];
              }
              {
                job_name = "mysqld";
                static_configs = [ { targets = [ "127.0.0.1:9104" ]; } ];
              }
              {
                job_name = "systemd";
                static_configs = [
                  {
                    targets = [ "127.0.0.1:9558" ];
                    labels.host = "omega";
                  }
                  {
                    targets = [ "${alfaIp}:9558" ];
                    labels.host = "Alfa";
                  }
                ];
              }
              {
                job_name = "wireguard";
                static_configs = [
                  {
                    targets = [ "127.0.0.1:9586" ];
                    labels.host = "omega";
                  }
                  {
                    targets = [ "${alfaIp}:9586" ];
                    labels.host = "Alfa";
                  }
                ];
              }
              {
                job_name = "zfs";
                static_configs = [
                  {
                    targets = [ "${alfaIp}:9134" ];
                    labels.host = "Alfa";
                  }
                ];
              }
              {
                job_name = "llama-cpp";
                static_configs = [
                  {
                    targets = [ "${alfaIp}:11434" ];
                    labels.host = "Alfa";
                  }
                ];
              }
            ];
          };
        };

        victorialogs = {
          enable = true;
          listenAddress = ":9428";
          extraOptions = [ "-retentionPeriod=30d" ];
        };

        grafana = {
          enable = true;
          declarativePlugins = with pkgs.grafanaPlugins; [
            prometheus
            victoriametrics-logs-datasource
          ];

          settings = {
            server = {
              http_addr = "127.0.0.1";
              http_port = 3003;
              domain = "grafana.${domain}";
              root_url = "https://grafana.${domain}/";
              enable_gzip = true;
            };
            security = {
              admin_user = "darkgui";
              secret_key = "$__file{/var/lib/grafana/secret_key}";
              cookie_secure = true;
              disable_gravatar = true;
            };
            users = {
              allow_sign_up = false;
              default_theme = "dark";
            };
            analytics = {
              reporting_enabled = false;
              check_for_updates = false;
              check_for_plugin_updates = false;
              feedback_links_enabled = false;
            };
          };

          provision = {
            enable = true;

            datasources.settings = {
              apiVersion = 1;
              datasources = [
                {
                  name = "VictoriaMetrics";
                  uid = "victoriametrics";
                  type = "prometheus";
                  access = "proxy";
                  url = "http://127.0.0.1:8428";
                  isDefault = true;
                  editable = false;
                }
                {
                  name = "VictoriaLogs";
                  uid = "victorialogs";
                  type = "victoriametrics-logs-datasource";
                  access = "proxy";
                  url = "http://127.0.0.1:9428";
                  isDefault = false;
                  editable = false;
                }
              ];
            };

            dashboards.settings = {
              apiVersion = 1;
              providers = [
                {
                  name = "Infra";
                  type = "file";
                  allowUiUpdates = true;
                  options.path = ./_dashboards;
                }
              ];
            };

            alerting = {
              contactPoints.settings = {
                apiVersion = 1;
                contactPoints = [
                  {
                    orgId = 1;
                    name = "ntfy";
                    receivers = [
                      {
                        uid = "ntfy-infra-alerts";
                        type = "webhook";
                        settings = {
                          url = "http://127.0.0.1:2586/infra-alerts";
                          httpMethod = "POST";
                        };
                      }
                    ];
                  }
                ];
              };

              policies.settings = {
                apiVersion = 1;
                policies = [
                  {
                    orgId = 1;
                    receiver = "ntfy";
                    group_by = [
                      "grafana_folder"
                      "alertname"
                    ];
                    group_wait = "30s";
                    group_interval = "5m";
                    repeat_interval = "4h";
                  }
                ];
              };
            };
          };
        };
      };

      # Ingestão de logs do Alloy (Alfa) restrita à malha NetBird (wt0).
      networking.firewall.interfaces.wt0.allowedTCPPorts = [ 9428 ];

      systemd.services = {
        grafana = {
          unitConfig.OnFailure = "backup-failure-notify@%n.service";
          preStart = ''
            if [ ! -s /var/lib/grafana/secret_key ]; then
              ${pkgs.openssl}/bin/openssl rand -hex 32 > /var/lib/grafana/secret_key
              chmod 0600 /var/lib/grafana/secret_key
            fi
          '';
        };

        victoriametrics.unitConfig.OnFailure = "backup-failure-notify@%n.service";
        victorialogs.unitConfig.OnFailure = "backup-failure-notify@%n.service";

        alloy = {
          after = [ "victorialogs.service" ];
          wants = [ "victorialogs.service" ];
        };
      };
    };
}
