{ config, ... }:
let
  inherit (config) inventory;
  catalog = import ./_catalog.nix { inherit (inventory) domain netbirdIps; };
  wt0Routers = map (s: "${s.id}@file") (builtins.filter (s: s.wt0Only or false) catalog) ++ [
    "technitium-doh@file"
    "vaultwarden-admin@file"
    "forgejo-metrics@file"
    "gatus-metrics@file"
    "miniflux-metrics@file"
  ];
in
{
  flake.modules.nixos.omega =
    { pkgs, ... }:
    {
      # Motor IPS comportamental (complementa o Fail2ban com cenários HTTP/SSH e reputação de IPs)
      services = {
        crowdsec = {
          enable = true;
          autoUpdateService = true;
          # Permite leitura de `/var/log/traefik/access.log` (`0640 traefik adm`)
          extraGroups = [ "adm" ];
          readOnlyPaths = [ "/var/log/traefik" ];

          hub.collections = [
            "crowdsecurity/linux"
            "crowdsecurity/sshd"
            "crowdsecurity/traefik"
          ];

          settings = {
            # Porta 8085 para evitar colisão com o Vaultwarden em 127.0.0.1:8080
            config = {
              api.server.listen_uri = "127.0.0.1:8085";
              prometheus = {
                enabled = true;
                level = "full";
                listen_addr = "127.0.0.1";
                listen_port = 6060;
              };
            };

            acquisitions = [
              {
                source = "journalctl";
                journalctl_filter = [ "_SYSTEMD_UNIT=sshd.service" ];
                labels.type = "syslog";
              }
              {
                filenames = [ "/var/log/traefik/access.log" ];
                labels.type = "traefik";
              }
            ];

            parsers.s02Enrich = [
              {
                name = "omega/internal-whitelist";
                description = "Ignora eventos originados de loopback, bridge Podman e malha NetBird";
                whitelist = {
                  reason = "Redes internas e VPN Mesh NetBird (wt0)";
                  ip = [
                    "127.0.0.1"
                    "::1"
                  ];
                  cidr = [
                    "127.0.0.0/8"
                    "172.30.0.0/24"
                    "fc00::/7"
                    "fe80::/10"
                    inventory.netbirdCidr
                  ];
                };
              }
              {
                name = "omega/wt0-only-403-whitelist";
                description = "Ignora 403 do middleware wt0-only do Traefik (ex.: abas abertas fora da VPN)";
                whitelist = {
                  reason = "Resposta 403 do ipAllowList wt0-only não indica ataque";
                  expression = map (
                    router: "evt.Line.Raw contains '\" 403 ' && evt.Line.Raw contains '\"${router}\"'"
                  ) wt0Routers;
                };
              }
            ];
          };
        };

        # Aplica bloqueios em sets dedicados do `nftables` (`crowdsec` / `crowdsec6`)
        crowdsec-firewall-bouncer = {
          enable = true;
          registerBouncer.enable = true;
        };
      };

      # LAPI restrito à bridge do Podman para o bouncer do netbird-proxy,
      # mantendo o loopback 127.0.0.1:8085 para cscli e firewall bouncer locais.
      networking.firewall.extraInputRules = ''
        iifname "podman*" tcp dport 8085 accept
      '';

      systemd = {
        sockets.crowdsec-netbird = {
          description = "CrowdSec LAPI socket on Podman netbird bridge";
          wantedBy = [ "sockets.target" ];
          listenStreams = [ "172.30.0.1:8085" ];
          socketConfig.FreeBind = true;
        };

        services = {
          crowdsec-netbird = {
            description = "Proxy CrowdSec LAPI from Podman bridge to loopback";
            requires = [
              "crowdsec-netbird.socket"
              "crowdsec.service"
            ];
            after = [
              "crowdsec-netbird.socket"
              "crowdsec.service"
            ];
            serviceConfig = {
              ExecStart = "${pkgs.systemd}/lib/systemd/systemd-socket-proxyd 127.0.0.1:8085";
              DynamicUser = true;
              PrivateTmp = true;
              NoNewPrivileges = true;
              ProtectSystem = "strict";
              ProtectHome = true;
            };
          };

          crowdsec.unitConfig.OnFailure = "backup-failure-notify@%n.service";
        };
      };
    };
}
