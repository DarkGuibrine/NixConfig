{
  hosts.omega.nixos =
    { pkgs, ... }:
    {
      virtualisation = {
        podman = {
          enable = true;
          defaultNetwork.settings.dns_enabled = true;
        };

        oci-containers = {
          backend = "podman";
          containers = {
            dns-server = {
              image = "docker.io/technitium/dns-server:latest";
              autoStart = true;
              extraOptions = [
                "--network=netbird"
                "--ip=172.30.0.53"
                "--sysctl=net.ipv4.ip_local_port_range=1024 65535"
              ];
              ports = [
                "53:53/udp"
                "53:53/tcp"
                "444:443/udp"
                "444:443/tcp"
                "83:80/tcp"
              ];
              environment = {
                DNS_SERVER_DOMAIN = "dns.darkgui.com.br";
                DNS_SERVER_LOG_FOLDER_PATH = "/var/log/technitium/dns";
              };
              environmentFiles = [
                "/var/lib/technitium/technitium.env"
              ];
              volumes = [
                "/var/lib/technitium/dns:/etc/dns"
                "/var/log/technitium/dns:/var/log/technitium/dns"
              ];
            };

            netbird-server = {
              image = "docker.io/netbirdio/netbird-server:latest";
              autoStart = true;
              dependsOn = [ "dns-server" ];
              extraOptions = [
                "--network=netbird"
                "--ip=172.30.0.2"
                "--dns=172.30.0.53"
              ];
              ports = [
                "3478:3478/udp"
              ];
              cmd = [
                "--config"
                "/etc/netbird/config.yaml"
              ];
              volumes = [
                "/var/lib/netbird/data:/var/lib/netbird"
                "/var/lib/netbird/config.yaml:/etc/netbird/config.yaml:ro"
              ];
            };

            netbird-dashboard = {
              image = "docker.io/netbirdio/dashboard:latest";
              autoStart = true;
              dependsOn = [ "dns-server" ];
              extraOptions = [
                "--network=netbird"
                "--ip=172.30.0.3"
                "--dns=172.30.0.53"
              ];
              environmentFiles = [
                "/var/lib/netbird/dashboard.env"
              ];
            };

            netbird-proxy = {
              image = "docker.io/netbirdio/reverse-proxy:latest";
              autoStart = true;
              dependsOn = [
                "netbird-server"
                "dns-server"
              ];
              extraOptions = [
                "--network=netbird"
                "--ip=172.30.0.5"
                "--dns=172.30.0.53"
              ];
              environmentFiles = [
                "/var/lib/netbird/proxy.env"
              ];
              volumes = [
                "/var/lib/netbird/proxy-certs:/certs"
              ];
            };

            vault-mirror = {
              image = "ghcr.io/nikitamgrimm/vault-mirror:latest";
              autoStart = true;
              cmd = [ "daemon" ];
              environmentFiles = [
                "/var/lib/vault-mirror/vault-mirror.env"
              ];
              volumes = [
                "/var/lib/vault-mirror/backups:/app/backups"
                "/etc/localtime:/etc/localtime:ro"
              ];
            };
          };
        };
      };

      systemd.services."podman-network-netbird" = {
        description = "Create Podman netbird bridge network";
        wantedBy = [ "multi-user.target" ];
        before = [
          "podman-dns-server.service"
          "podman-netbird-server.service"
          "podman-netbird-dashboard.service"
          "podman-netbird-proxy.service"
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStart = pkgs.writeShellScript "create-netbird-network" ''
            if ! ${pkgs.podman}/bin/podman network exists netbird; then
              ${pkgs.podman}/bin/podman network create --subnet 172.30.0.0/24 --gateway 172.30.0.1 netbird
            fi
          '';
        };
      };
    };
}
