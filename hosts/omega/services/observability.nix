# Hub de observabilidade no omega: VictoriaMetrics, VictoriaLogs e Grafana.
{ config, ... }:
let
  inherit (config) inventory;
in
{
  flake.modules.nixos.omega =
    { lib, pkgs, ... }:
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
          dashboardUid ? null,
        }:
        {
          inherit uid title for;
          condition = "B";
          noDataState = "OK";
          execErrState = "Error";
          annotations = {
            inherit summary;
          }
          // lib.optionalAttrs (dashboardUid != null) {
            runbook_url = "https://grafana.${domain}/d/${dashboardUid}";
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
          zfs = true;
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
                job_name = "oxicloud";
                static_configs = [
                  {
                    targets = [ "127.0.0.1:9186" ];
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
                    targets = [ "127.0.0.1:9134" ];
                    labels.host = "omega";
                  }
                  {
                    targets = [ "${alfaIp}:9134" ];
                    labels.host = "Alfa";
                  }
                ];
              }
              {
                job_name = "grafana";
                static_configs = [
                  {
                    targets = [ "127.0.0.1:3003" ];
                    labels.host = "omega";
                  }
                ];
              }
              {
                job_name = "alloy";
                static_configs = [
                  {
                    targets = [ "127.0.0.1:12345" ];
                    labels.host = "omega";
                  }
                  {
                    targets = [ "${alfaIp}:12345" ];
                    labels.host = "Alfa";
                  }
                ];
              }
              {
                job_name = "ncro";
                static_configs = [
                  {
                    targets = [ "127.0.0.1:8081" ];
                    labels.host = "omega";
                  }
                  {
                    targets = [ "${alfaIp}:8081" ];
                    labels.host = "Alfa";
                  }
                ];
              }
              {
                job_name = "netbird-server";
                static_configs = [
                  {
                    targets = [ "172.30.0.2:9090" ];
                    labels.host = "omega";
                  }
                ];
              }
              {
                job_name = "netbird-proxy";
                static_configs = [
                  {
                    targets = [ "172.30.0.5:8080" ];
                    labels.host = "omega";
                  }
                ];
              }
            ];
          };
        };

        victorialogs = {
          enable = true;
          listenAddress = "127.0.0.1:9428";
          extraOptions = [ "-retentionPeriod=30d" ];
        };

        grafana = {
          enable = true;
          declarativePlugins = with pkgs.grafanaPlugins; [
            prometheus
            victoriametrics-logs-datasource
            victoriametrics-metrics-datasource
            grafana-metricsdrilldown-app
            grafana-polystat-panel
            marcusolsson-dynamictext-panel
            volkovlabs-echarts-panel
            grafana-clock-panel
            volkovlabs-variable-panel
            marcusolsson-json-datasource
            marcusolsson-calendar-panel
            grafana-github-datasource
            volkovlabs-form-panel
            yesoreyeram-infinity-datasource
          ];

          settings = {
            server = {
              http_addr = "127.0.0.1";
              http_port = 3003;
              domain = "grafana.${domain}";
              root_url = "https://grafana.${domain}/";
              enforce_domain = true;
              enable_gzip = true;
            };
            database = {
              type = "sqlite3";
              wal = true;
              cache_mode = "shared";
              query_retries = 5;
              transaction_retries = 5;
            };
            security = {
              admin_user = "darkgui";
              secret_key = "$__file{/var/lib/grafana/secret_key}";
              cookie_secure = true;
              cookie_samesite = "strict";
              disable_gravatar = true;
            };
            users = {
              allow_sign_up = false;
              allow_org_create = false;
              default_theme = "dark";
              default_language = "pt-BR";
              home_page = "/d/infra-overview";
            };
            analytics = {
              reporting_enabled = false;
              check_for_updates = false;
              check_for_plugin_updates = false;
              feedback_links_enabled = false;
            };
            news.news_feed_enabled = false;
            snapshots.external_enabled = false;
            dashboards.min_refresh_interval = "10s";
            date_formats.default_timezone = "America/Bahia";
            metrics.enabled = true;
            "unified_alerting.state_history" = {
              enabled = true;
              backend = "annotations";
            };
            "unified_alerting.state_history.annotations" = {
              max_age = "720h";
              max_annotations_to_keep = 10000;
            };
          };

          provision = {
            enable = true;

            datasources.settings = {
              apiVersion = 1;
              prune = true;
              datasources = [
                {
                  name = "VictoriaMetrics";
                  uid = "victoriametrics";
                  type = "prometheus";
                  access = "proxy";
                  url = "http://127.0.0.1:8428";
                  isDefault = true;
                  editable = false;
                  jsonData = {
                    timeInterval = "30s";
                    httpMethod = "POST";
                    prometheusType = "Prometheus";
                    manageAlerts = false;
                  };
                }
                {
                  name = "VictoriaMetrics (MetricsQL)";
                  uid = "victoriametrics-native";
                  type = "victoriametrics-metrics-datasource";
                  access = "proxy";
                  url = "http://127.0.0.1:8428";
                  isDefault = false;
                  editable = false;
                  jsonData = {
                    timeInterval = "30s";
                    httpMethod = "POST";
                  };
                }
                {
                  name = "VictoriaLogs";
                  uid = "victorialogs";
                  type = "victoriametrics-logs-datasource";
                  access = "proxy";
                  url = "http://127.0.0.1:9428";
                  isDefault = false;
                  editable = false;
                  jsonData = {
                    maxLines = 1000;
                  };
                }
                {
                  name = "Infinity";
                  uid = "infinity";
                  type = "yesoreyeram-infinity-datasource";
                  access = "proxy";
                  isDefault = false;
                  editable = false;
                  jsonData = {
                    allowedHosts = [
                      "http://127.0.0.1:3001"
                      "http://127.0.0.1:3000"
                      "http://172.30.0.53:5380"
                      "https://api.github.com"
                    ];
                    timeoutInSeconds = 30;
                  };
                }
              ];
            };

            dashboards.settings = {
              apiVersion = 1;
              providers = [
                {
                  name = "Infra";
                  type = "file";
                  allowUiUpdates = false;
                  disableDeletion = true;
                  updateIntervalSeconds = 30;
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
                          url = "http://127.0.0.1:2586/infra-alerts?template=grafana&priority=high&tags=warning,grafana";
                          httpMethod = "POST";
                        };
                      }
                    ];
                  }
                  {
                    orgId = 1;
                    name = "ntfy-critical";
                    receivers = [
                      {
                        uid = "ntfy-infra-alerts-critical";
                        type = "webhook";
                        settings = {
                          url = "http://127.0.0.1:2586/infra-alerts?template=grafana&priority=urgent&tags=rotating_light,grafana";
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
                    routes = [
                      {
                        receiver = "ntfy-critical";
                        object_matchers = [
                          [
                            "severity"
                            "="
                            "critical"
                          ]
                        ];
                        group_wait = "15s";
                        group_interval = "5m";
                        repeat_interval = "1h";
                      }
                    ];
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
                        uid = "target-down";
                        title = "Target Prometheus fora do ar";
                        expr = "up";
                        mathExpr = "$A == 0";
                        for = "5m";
                        severity = "critical";
                        dashboardUid = "infra-overview";
                        summary = "Um target monitorado (exporter/serviço) está inacessível há mais de 5 minutos.";
                      })
                      (mkAlertRule {
                        uid = "systemd-unit-failed";
                        title = "Unidade systemd em falha";
                        expr = ''systemd_unit_state{state="failed"}'';
                        mathExpr = "$A == 1";
                        for = "2m";
                        severity = "critical";
                        dashboardUid = "infra-overview";
                        summary = "Unidade systemd em estado failed detectada.";
                      })
                      (mkAlertRule {
                        uid = "zfs-pool-unhealthy";
                        title = "Pool ZFS degradado ou com falha";
                        expr = "zfs_pool_health";
                        mathExpr = "$A != 0";
                        for = "1m";
                        severity = "critical";
                        dashboardUid = "hosts-zfs-network";
                        summary = "Pool ZFS (Alfa ou omega) não está em estado ONLINE (health != 0).";
                      })
                      (mkAlertRule {
                        uid = "zfs-pool-high-usage";
                        title = "Uso do pool ZFS acima de 85%";
                        expr = "zfs_pool_allocated_bytes / zfs_pool_size_bytes";
                        mathExpr = "$A > 0.85";
                        for = "10m";
                        severity = "warning";
                        dashboardUid = "hosts-zfs-network";
                        summary = "Ocupação de um pool ZFS (Alfa ou omega) ultrapassou 85%.";
                      })
                      (mkAlertRule {
                        uid = "traefik-5xx-spike";
                        title = "Pico de erros 5xx no Traefik";
                        expr = ''sum(rate(traefik_service_requests_total{code=~"5.."}[5m]))'';
                        mathExpr = "$A > 0.1";
                        for = "3m";
                        severity = "critical";
                        dashboardUid = "edge-security";
                        summary = "Taxa de respostas HTTP 5xx no Traefik acima de 0.1 req/s.";
                      })
                      (mkAlertRule {
                        uid = "tls-cert-expiring";
                        title = "Certificado TLS expirando em menos de 14 dias";
                        expr = "min by (name) (gatus_results_certificate_expiration_seconds)";
                        mathExpr = "$A < 1209600";
                        for = "1h";
                        severity = "warning";
                        dashboardUid = "infra-overview";
                        summary = "Certificado TLS com menos de 14 dias restantes antes da expiração.";
                      })
                      (mkAlertRule {
                        uid = "traefik-cert-expiring";
                        title = "Certificado TLS do Traefik expirando em menos de 14 dias";
                        expr = "traefik_tls_certs_not_after - time()";
                        mathExpr = "$A < 1209600";
                        for = "1h";
                        severity = "warning";
                        dashboardUid = "edge-security";
                        summary = "Um certificado TLS servido pelo Traefik expira em menos de 14 dias.";
                      })
                      (mkAlertRule {
                        uid = "postgres-down";
                        title = "PostgreSQL fora do ar";
                        expr = "pg_up";
                        mathExpr = "$A == 0";
                        for = "2m";
                        severity = "critical";
                        dashboardUid = "databases-apps";
                        summary = "Exporter do PostgreSQL no omega reportou pg_up == 0.";
                      })
                      (mkAlertRule {
                        uid = "mysql-down";
                        title = "MariaDB (Forgejo) fora do ar";
                        expr = "mysql_up";
                        mathExpr = "$A == 0";
                        for = "2m";
                        severity = "critical";
                        dashboardUid = "databases-apps";
                        summary = "Exporter do MariaDB/MySQL no omega reportou mysql_up == 0.";
                      })
                      (mkAlertRule {
                        uid = "miniflux-broken-feeds";
                        title = "Miniflux com mais de 5 feeds quebrados";
                        expr = "miniflux_broken_feeds";
                        mathExpr = "$A > 5";
                        for = "1h";
                        severity = "warning";
                        dashboardUid = "databases-apps";
                        summary = "Miniflux acumulou mais de 5 feeds com erro de atualização.";
                      })
                      (mkAlertRule {
                        uid = "root-disk-high-usage";
                        title = "Disco raiz (/) acima de 85%";
                        expr = ''1 - (node_filesystem_avail_bytes{mountpoint="/",fstype!~"tmpfs|overlay"} / node_filesystem_size_bytes{mountpoint="/",fstype!~"tmpfs|overlay"})'';
                        mathExpr = "$A > 0.85";
                        for = "10m";
                        severity = "warning";
                        dashboardUid = "infra-overview";
                        summary = "Uso do disco raiz (/) ultrapassou 85%.";
                      })
                      (mkAlertRule {
                        uid = "omega-memory-high-usage";
                        title = "Memória RAM do omega acima de 90%";
                        expr = ''1 - (node_memory_MemAvailable_bytes{host="omega"} / node_memory_MemTotal_bytes{host="omega"})'';
                        mathExpr = "$A > 0.90";
                        for = "10m";
                        severity = "warning";
                        dashboardUid = "infra-overview";
                        summary = "Memória RAM do omega acima de 90% por mais de 10 minutos.";
                      })
                      (mkAlertRule {
                        uid = "gatus-endpoint-down";
                        title = "Endpoint Gatus fora do ar";
                        expr = "min by (name) (gatus_results_endpoint_success)";
                        mathExpr = "$A == 0";
                        for = "3m";
                        severity = "critical";
                        dashboardUid = "infra-overview";
                        summary = "Endpoint monitorado pelo Gatus falhou no healthcheck por mais de 3 minutos.";
                      })
                      (mkAlertRule {
                        uid = "restic-backup-stale";
                        title = "Backup Restic atrasado";
                        expr = ''time() - backup_last_success_timestamp_seconds{job="restic-backups-proton"}'';
                        mathExpr = "$A > 108000";
                        for = "30m";
                        severity = "critical";
                        dashboardUid = "infra-overview";
                        summary = "O backup Restic (restic-backups-proton) não conclui com sucesso há mais de 30 horas.";
                      })
                      (mkAlertRule {
                        uid = "vaultwarden-backup-stale";
                        title = "Backup do Vaultwarden atrasado";
                        expr = ''time() - backup_last_success_timestamp_seconds{job="vaultwarden-dropbox-backup"}'';
                        mathExpr = "$A > 43200";
                        for = "30m";
                        severity = "critical";
                        dashboardUid = "infra-overview";
                        summary = "O backup do Vaultwarden não conclui com sucesso há mais de 12 horas.";
                      })
                      (mkAlertRule {
                        uid = "netbird-dns-backup-stale";
                        title = "Backup do NetBird/DNS atrasado";
                        expr = ''time() - backup_last_success_timestamp_seconds{job="netbird-dns-dropbox-backup"}'';
                        mathExpr = "$A > 108000";
                        for = "30m";
                        severity = "critical";
                        dashboardUid = "infra-overview";
                        summary = "O backup do NetBird/DNS não conclui com sucesso há mais de 30 horas.";
                      })
                      (mkAlertRule {
                        uid = "forgejo-backup-stale";
                        title = "Backup do Forgejo atrasado";
                        expr = ''time() - backup_last_success_timestamp_seconds{job="forgejo-cloud-backup"}'';
                        mathExpr = "$A > 108000";
                        for = "30m";
                        severity = "critical";
                        dashboardUid = "infra-overview";
                        summary = "O backup do Forgejo não conclui com sucesso há mais de 30 horas.";
                      })
                      (mkAlertRule {
                        uid = "host-secrets-backup-stale";
                        title = "Backup das chaves de host atrasado";
                        expr = ''time() - backup_last_success_timestamp_seconds{job="host-secrets-backup"}'';
                        mathExpr = "$A > 108000";
                        for = "30m";
                        severity = "critical";
                        dashboardUid = "infra-overview";
                        summary = "O backup das chaves de host/rclone não conclui com sucesso há mais de 30 horas.";
                      })
                      (mkAlertRule {
                        uid = "restic-read-check-stale";
                        title = "Check Restic semanal atrasado";
                        expr = ''time() - backup_last_success_timestamp_seconds{job="restic-check-proton-read"}'';
                        mathExpr = "$A > 691200";
                        for = "1h";
                        severity = "warning";
                        dashboardUid = "infra-overview";
                        summary = "O check Restic com leitura de dados não conclui com sucesso há mais de 8 dias.";
                      })
                      (mkAlertRule {
                        uid = "restic-mirror-sync-stale";
                        title = "Espelho Restic local desatualizado";
                        expr = ''time() - backup_last_success_timestamp_seconds{job="restic-mirror-sync"}'';
                        mathExpr = "$A > 108000";
                        for = "30m";
                        severity = "warning";
                        dashboardUid = "infra-overview";
                        summary = "O espelho local do repositório Restic no omega não conclui há mais de 30 horas.";
                      })
                      (mkAlertRule {
                        uid = "restic-mirror-pull-stale";
                        title = "Segunda cópia Restic no Alfa desatualizada";
                        expr = ''time() - backup_last_success_timestamp_seconds{job="restic-mirror-pull"}'';
                        mathExpr = "$A > 129600";
                        for = "1h";
                        severity = "warning";
                        dashboardUid = "infra-overview";
                        summary = "A cópia Restic no Alfa não é sincronizada há mais de 36 horas.";
                      })
                    ];
                  }
                ];
              };
            };
          };
        };
      };

      # Ingestão de logs do Alloy (Alfa) restrita ao IP da malha NetBird (wt0),
      # mantendo loopback 127.0.0.1:9428 para Grafana/Alloy locais sem bind wildcard.
      networking.firewall.interfaces.wt0.allowedTCPPorts = [ 9428 ];

      systemd = {
        sockets.victorialogs-netbird = {
          description = "VictoriaLogs HTTP socket on NetBird (wt0)";
          wantedBy = [ "sockets.target" ];
          listenStreams = [ "${inventory.netbirdIps.omega}:9428" ];
          socketConfig.FreeBind = true;
        };

        services = {
          victorialogs-netbird = {
            description = "Proxy VictoriaLogs from NetBird (wt0) to loopback";
            requires = [
              "victorialogs-netbird.socket"
              "victorialogs.service"
            ];
            after = [
              "victorialogs-netbird.socket"
              "victorialogs.service"
            ];
            serviceConfig = {
              ExecStart = "${pkgs.systemd}/lib/systemd/systemd-socket-proxyd 127.0.0.1:9428";
              DynamicUser = true;
              PrivateTmp = true;
              NoNewPrivileges = true;
              ProtectSystem = "strict";
              ProtectHome = true;
            };
          };

          grafana = {
            unitConfig.OnFailure = "backup-failure-notify@%n.service";
            preStart = ''
              if [ ! -s /var/lib/grafana/secret_key ]; then
                umask 0077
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
    };
}
