{ config, ... }:
let
  inherit (config) inventory;
in
{
  flake.modules.nixos.omega = _: {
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
          ];
        };
      };

      # Aplica bloqueios em sets dedicados do `nftables` (`crowdsec` / `crowdsec6`)
      crowdsec-firewall-bouncer = {
        enable = true;
        registerBouncer.enable = true;
      };
    };

    systemd.services.crowdsec.unitConfig.OnFailure = "backup-failure-notify@%n.service";
  };
}
