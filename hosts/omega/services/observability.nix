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
      mkAlertRule =
        {
          uid,
          title,
          expr,
          mathExpr,
          for ? "5m",
          summary,
          severity ? "warning",
        }:
        {
          inherit uid title for;
          condition = "B";
          noDataState = "OK";
          execErrState = "Error";
          annotations = {
            inherit summary;
          };
          labels = {
            inherit severity;
          };
          data = [
            {
              refId = "A";
              datasourceUid = "victoriametrics";
              relativeTimeRange = {
                from = 600;
                to = 0;
              };
              model = {
                datasource = {
                  type = "prometheus";
                  uid = "victoriametrics";
                };
                inherit expr;
                instant = true;
                range = false;
                refId = "A";
              };
            }
            {
              refId = "B";
              datasourceUid = "__expr__";
              relativeTimeRange = {
                from = 600;
                to = 0;
              };
              model = {
                datasource = {
                  type = "__expr__";
                  uid = "__expr__";
                };
                expression = mathExpr;
                refId = "B";
                type = "math";
              };
            }
          ];
        };
    in
    {
      observability = {
        exporters = {
          postgres = true;
          mysqld = true;
        };

        alloy.extraLogs = ''
          local.file_match "traefik_access" {
            path_targets = [{
              "__path__" = "/var/log/traefik/access.log",
              host       = "omega",
              job        = "traefik",
            }]
          }

          loki.source.file "traefik_access" {
            targets    = local.file_match.traefik_access.targets
            forward_to = [loki.process.traefik_access.receiver]
          }

          loki.process "traefik_access" {
            stage.regex {
              expression = `^\S+ \S+ \S+ \[[^\]]+\] "(?P<method>\S+) \S+ [^"]+" (?P<status>\d{3}) \d+ "[^"]*" "[^"]*" \d+ "(?P<router>[^"]+)"`
            }

            stage.labels {
              values = {
                method = "",
                status = "",
                router = "",
              }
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
                static_configs = [
                  {
                    targets = [ "127.0.0.1:8428" ];
                    labels.host = "omega";
                  }
                ];
              }
              {
                job_name = "victorialogs";
                static_configs = [
                  {
                    targets = [ "127.0.0.1:9428" ];
                    labels.host = "omega";
                  }
                ];
              }
              {
                job_name = "traefik";
                static_configs = [
                  {
                    targets = [ "127.0.0.1:8082" ];
                    labels.host = "omega";
                  }
                ];
              }
              {
                job_name = "crowdsec";
                static_configs = [
                  {
                    targets = [ "127.0.0.1:6060" ];
                    labels.host = "omega";
                  }
                ];
              }
              {
                job_name = "gatus";
                static_configs = [
                  {
                    targets = [ "127.0.0.1:3001" ];
                    labels.host = "omega";
                  }
                ];
              }
              {
                job_name = "forgejo";
                static_configs = [
                  {
                    targets = [ "127.0.0.1:3000" ];
                    labels.host = "omega";
                  }
                ];
              }
              {
                job_name = "miniflux";
                static_configs = [
                  {
                    targets = [ "127.0.0.1:8092" ];
                    labels.host = "omega";
                  }
                ];
              }
              {
                job_name = "ntfy";
                static_configs = [
                  {
                    targets = [ "127.0.0.1:9095" ];
                    labels.host = "omega";
                  }
                ];
              }
              {
                job_name = "postgres";
                static_configs = [
                  {
                    targets = [ "127.0.0.1:9187" ];
                    labels.host = "omega";
                  }
                ];
              }
              {
                job_name = "mysqld";
                static_configs = [
                  {
                    targets = [ "127.0.0.1:9104" ];
                    labels.host = "omega";
                  }
                ];
              }
              {
                job_name = "node";
                static_configs = [
                  {
                    targets = [ "127.0.0.1:9100" ];
                    labels.host = "omega";
                  }
                  {
                    targets = [ "${alfaIp}:9100" ];
                    labels.host = "Alfa";
                  }
                ];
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

              rules.settings = {
                apiVersion = 1;
                groups = [
                  {
                    orgId = 1;
                    name = "Infra";
                    folder = "Infra";
                    interval = "1m";
                    rules = [
                      (mkAlertRule {
                        uid = "omega-target-down";
                        title = "Target do omega fora do ar";
                        expr = ''up{host="omega"}'';
                        mathExpr = "$A == 0";
                        for = "5m";
                        severity = "critical";
                        summary = "Um target monitorado no omega está inacessível há mais de 5 minutos.";
                      })
                      (mkAlertRule {
                        uid = "systemd-unit-failed";
                        title = "Unidade systemd em falha";
                        expr = ''systemd_unit_state{state="failed"}'';
                        mathExpr = "$A == 1";
                        for = "2m";
                        severity = "critical";
                        summary = "Unidade systemd em estado failed detectada.";
                      })
                      (mkAlertRule {
                        uid = "zfs-pool-unhealthy";
                        title = "Pool ZFS do Alfa degradado ou com falha";
                        expr = "zfs_pool_health";
                        mathExpr = "$A != 0";
                        for = "1m";
                        severity = "critical";
                        summary = "Pool ZFS não está em estado ONLINE (health != 0).";
                      })
                      (mkAlertRule {
                        uid = "zfs-pool-high-usage";
                        title = "Uso do pool ZFS acima de 85%";
                        expr = "zfs_pool_allocated_bytes / zfs_pool_size_bytes";
                        mathExpr = "$A > 0.85";
                        for = "10m";
                        severity = "warning";
                        summary = "Ocupação do pool ZFS no Alfa ultrapassou 85%.";
                      })
                      (mkAlertRule {
                        uid = "traefik-5xx-spike";
                        title = "Pico de erros 5xx no Traefik";
                        expr = ''sum(rate(traefik_service_requests_total{code=~"5.."}[5m]))'';
                        mathExpr = "$A > 0.1";
                        for = "3m";
                        severity = "critical";
                        summary = "Taxa de respostas HTTP 5xx no Traefik acima de 0.1 req/s.";
                      })
                      (mkAlertRule {
                        uid = "tls-cert-expiring";
                        title = "Certificado TLS expirando em menos de 14 dias";
                        expr = "min by (name) (gatus_results_certificate_expiration_seconds)";
                        mathExpr = "$A < 1209600";
                        for = "1h";
                        severity = "warning";
                        summary = "Certificado TLS com menos de 14 dias restantes antes da expiração.";
                      })
                      (mkAlertRule {
                        uid = "postgres-down";
                        title = "PostgreSQL fora do ar";
                        expr = "pg_up";
                        mathExpr = "$A == 0";
                        for = "2m";
                        severity = "critical";
                        summary = "Exporter do PostgreSQL no omega reportou pg_up == 0.";
                      })
                      (mkAlertRule {
                        uid = "mysql-down";
                        title = "MariaDB (Forgejo) fora do ar";
                        expr = "mysql_up";
                        mathExpr = "$A == 0";
                        for = "2m";
                        severity = "critical";
                        summary = "Exporter do MariaDB/MySQL no omega reportou mysql_up == 0.";
                      })
                      (mkAlertRule {
                        uid = "miniflux-broken-feeds";
                        title = "Miniflux com mais de 5 feeds quebrados";
                        expr = "miniflux_broken_feeds";
                        mathExpr = "$A > 5";
                        for = "1h";
                        severity = "warning";
                        summary = "Miniflux acumulou mais de 5 feeds com erro de atualização.";
                      })
                    ];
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
