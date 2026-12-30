# Coleta de métricas (exporters Prometheus) e logs (Grafana Alloy -> VictoriaLogs).
_: {
  flake.modules.nixos.observability =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.observability;
      isLoopback = lib.elem cfg.exporterListenAddress [
        "127.0.0.1"
        "::1"
      ];
      ncroNetbirdProxy = cfg.exporters.ncro && (config.services.ncro.enable or false) && !isLoopback;
      ncroPort = config.services.ncro.port;
    in
    {
      options.observability = {
        logsEndpoint = lib.mkOption {
          type = lib.types.str;
          default = "http://127.0.0.1:9428/insert/loki/api/v1/push";
          description = "Endpoint Loki-push do VictoriaLogs para onde o Alloy envia logs.";
        };

        exporterListenAddress = lib.mkOption {
          type = lib.types.str;
          default = "127.0.0.1";
          description = "Endereço de escuta dos exporters Prometheus (IP da wt0 quando exposto à malha).";
        };

        exporters = {
          node = lib.mkOption {
            type = lib.types.bool;
            default = true;
            description = "Habilita o node_exporter (CPU, RAM, disco, rede e ZFS ARC).";
          };
          systemd = lib.mkOption {
            type = lib.types.bool;
            default = true;
            description = "Habilita o exporter de unidades e timers do systemd.";
          };
          wireguard = lib.mkOption {
            type = lib.types.bool;
            default = true;
            description = "Habilita o exporter da interface WireGuard/NetBird.";
          };
          zfs = lib.mkOption {
            type = lib.types.bool;
            default = false;
            description = "Habilita o exporter de pools e ARC do ZFS.";
          };
          postgres = lib.mkOption {
            type = lib.types.bool;
            default = false;
            description = "Habilita o exporter local do PostgreSQL.";
          };
          mysqld = lib.mkOption {
            type = lib.types.bool;
            default = false;
            description = "Habilita o exporter local do MySQL/MariaDB.";
          };
          ncro = lib.mkOption {
            type = lib.types.bool;
            default = true;
            description = "Expõe o socket HTTP/métricas do ncro na malha quando exporterListenAddress não é loopback.";
          };
        };

        alloy.extraLogs = lib.mkOption {
          type = lib.types.lines;
          default = "";
          description = "Blocos extras de coleta Alloy (ex.: access log do Traefik).";
        };
      };

      config = {
        services = {
          prometheus.exporters = {
            node = lib.mkIf cfg.exporters.node {
              enable = true;
              listenAddress = cfg.exporterListenAddress;
              extraFlags = [
                "--collector.textfile.directory=/var/lib/backup-status"
              ];
            };

            systemd = lib.mkIf cfg.exporters.systemd {
              enable = true;
              listenAddress = cfg.exporterListenAddress;
            };

            wireguard = lib.mkIf cfg.exporters.wireguard {
              enable = true;
              listenAddress = cfg.exporterListenAddress;
              interfaces = [ "wt0" ];
              latestHandshakeDelay = true;
            };

            zfs = lib.mkIf cfg.exporters.zfs {
              enable = true;
              listenAddress = cfg.exporterListenAddress;
            };

            postgres = lib.mkIf cfg.exporters.postgres {
              enable = true;
              listenAddress = cfg.exporterListenAddress;
              runAsLocalSuperUser = true;
            };

            mysqld = lib.mkIf cfg.exporters.mysqld {
              enable = true;
              listenAddress = cfg.exporterListenAddress;
              runAsLocalSuperUser = true;
              configFile = pkgs.writeText "mysqld-exporter.cnf" ''
                [client]
                user=${config.services.mysql.user}
                socket=/run/mysqld/mysqld.sock
              '';
            };
          };

          alloy = {
            enable = true;
            extraFlags = [
              "--server.http.listen-addr=${cfg.exporterListenAddress}:12345"
            ];
          };
        };

        environment.etc."alloy/config.alloy".text = ''
          loki.relabel "journal" {
            forward_to = []

            rule {
              source_labels = ["__journal__systemd_unit"]
              target_label  = "unit"
            }

            rule {
              source_labels = ["__journal_priority_keyword"]
              target_label  = "level"
            }

            rule {
              source_labels = ["__journal_syslog_identifier"]
              target_label  = "syslog_identifier"
            }
          }

          loki.source.journal "systemd" {
            max_age       = "12h"
            relabel_rules = loki.relabel.journal.rules
            labels        = {
              host = "${config.networking.hostName}",
              job  = "systemd-journal",
            }
            forward_to    = [loki.write.victorialogs.receiver]
          }
          ${cfg.alloy.extraLogs}
          loki.write "victorialogs" {
            endpoint {
              url = "${cfg.logsEndpoint}"
            }
          }
        '';

        systemd = {
          sockets.ncro-netbird = lib.mkIf ncroNetbirdProxy {
            description = "Socket proxy HTTP/métricas do ncro na malha NetBird (wt0)";
            wantedBy = [ "sockets.target" ];
            listenStreams = [ "${cfg.exporterListenAddress}:${toString ncroPort}" ];
            socketConfig.FreeBind = true;
          };

          services = {
            ncro-netbird = lib.mkIf ncroNetbirdProxy {
              description = "Proxy HTTP/métricas do ncro na malha NetBird (wt0) para loopback";
              requires = [
                "ncro-netbird.socket"
                "ncro.service"
              ];
              after = [
                "ncro-netbird.socket"
                "ncro.service"
              ];
              serviceConfig = {
                ExecStart = "${pkgs.systemd}/lib/systemd/systemd-socket-proxyd 127.0.0.1:${toString ncroPort}";
                DynamicUser = true;
                PrivateTmp = true;
                NoNewPrivileges = true;
                ProtectSystem = "strict";
                ProtectHome = true;
              };
            };

            alloy.serviceConfig = {
              SupplementaryGroups = [ "systemd-journal" ] ++ lib.optional (cfg.alloy.extraLogs != "") "adm";
              ReadOnlyPaths = lib.mkIf (cfg.alloy.extraLogs != "") [ "/var/log/traefik" ];
            };
          };
        };

        networking.firewall.interfaces.wt0.allowedTCPPorts = lib.mkIf (!isLoopback) (
          [ 12345 ]
          ++ lib.optional cfg.exporters.node 9100
          ++ lib.optional cfg.exporters.systemd 9558
          ++ lib.optional cfg.exporters.wireguard 9586
          ++ lib.optional cfg.exporters.zfs 9134
          ++ lib.optional cfg.exporters.postgres 9187
          ++ lib.optional cfg.exporters.mysqld 9104
          ++ lib.optional ncroNetbirdProxy ncroPort
        );
      };
    };
}
