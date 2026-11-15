{
  hosts.omega.nixos =
    {
      config,
      inventory,
      lib,
      pkgs,
      ...
    }:
    lib.mkMerge [
      {
        sops = {
          secrets = {
            "technitium/admin_password" = { };
            "netbird/proxy_token" = { };
          };

          templates = {
            "technitium.env".content = ''
              DNS_SERVER_ADMIN_PASSWORD=${config.sops.placeholder."technitium/admin_password"}
            '';

            "netbird-proxy.env".content = ''
              NB_PROXY_TOKEN=${config.sops.placeholder."netbird/proxy_token"}
            '';
          };
        };

        systemd = {
          services."podman-network-netbird" = {
            description = "Create Podman netbird bridge network";
            wantedBy = [ "multi-user.target" ];
            requiredBy = [
              "podman-dns-server.service"
              "podman-netbird-server.service"
              "podman-netbird-dashboard.service"
              "podman-netbird-proxy.service"
            ];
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
                  ${pkgs.podman}/bin/podman network create --disable-dns --subnet 172.30.0.0/24 --gateway 172.30.0.1 netbird
                fi
              '';
            };
          };

          timers.netbird-dns-dropbox-backup = {
            description = "Daily backup of NetBird Server and Technitium DNS state to Dropbox";
            wantedBy = [ "timers.target" ];
            timerConfig = {
              OnCalendar = "04:15";
              Persistent = true;
            };
          };
        };

        virtualisation.oci-containers.containers = {
          dns-server = {
            image = "docker.io/technitium/dns-server:latest";
            pull = "newer";
            autoStart = true;
            extraOptions = [
              "--label=io.containers.autoupdate=registry"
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
              DNS_SERVER_DOMAIN = "dns.${inventory.domain}";
              DNS_SERVER_LOG_FOLDER_PATH = "/var/log/technitium/dns";
            };
            environmentFiles = [
              config.sops.templates."technitium.env".path
            ];
            volumes = [
              "/var/lib/technitium/dns:/etc/dns"
              "/var/log/technitium/dns:/var/log/technitium/dns"
            ];
          };

          netbird-server = {
            image = "docker.io/netbirdio/netbird-server:latest";
            pull = "newer";
            autoStart = true;
            dependsOn = [ "dns-server" ];
            extraOptions = [
              "--label=io.containers.autoupdate=registry"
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
            pull = "newer";
            autoStart = true;
            dependsOn = [ "dns-server" ];
            extraOptions = [
              "--label=io.containers.autoupdate=registry"
              "--network=netbird"
              "--ip=172.30.0.3"
              "--dns=172.30.0.53"
            ];
            environment = {
              NETBIRD_MGMT_API_ENDPOINT = "https://netbird.${inventory.domain}";
              NETBIRD_MGMT_GRPC_API_ENDPOINT = "https://netbird.${inventory.domain}";
              AUTH_AUDIENCE = "netbird-dashboard";
              AUTH_CLIENT_ID = "netbird-dashboard";
              AUTH_CLIENT_SECRET = "";
              AUTH_AUTHORITY = "https://netbird.${inventory.domain}/oauth2";
              USE_AUTH0 = "false";
              AUTH_SUPPORTED_SCOPES = "openid profile email groups";
              AUTH_REDIRECT_URI = "/nb-auth";
              AUTH_SILENT_REDIRECT_URI = "/nb-silent-auth";
              NGINX_SSL_PORT = "443";
              LETSENCRYPT_DOMAIN = "none";
            };
          };

          netbird-proxy = {
            image = "docker.io/netbirdio/reverse-proxy:latest";
            pull = "newer";
            autoStart = true;
            dependsOn = [
              "netbird-server"
              "dns-server"
            ];
            extraOptions = [
              "--label=io.containers.autoupdate=registry"
              "--network=netbird"
              "--ip=172.30.0.5"
              "--dns=172.30.0.53"
            ];
            environment = {
              NB_PROXY_DEBUG_LOGS = "false";
              NB_PROXY_MANAGEMENT_ADDRESS = "http://172.30.0.2:80";
              NB_PROXY_ALLOW_INSECURE = "true";
              NB_PROXY_DOMAIN = inventory.domain;
              NB_PROXY_ADDRESS = ":8443";
              NB_PROXY_CERTIFICATE_DIRECTORY = "/certs";
              NB_PROXY_ACME_CERTIFICATES = "true";
              NB_PROXY_ACME_CHALLENGE_TYPE = "tls-alpn-01";
              NB_PROXY_FORWARDED_PROTO = "https";
              NB_PROXY_PROXY_PROTOCOL = "true";
              NB_PROXY_PRIVATE = "true";
              NB_PROXY_TRUSTED_PROXIES = "172.30.0.1,172.30.0.10";
            };
            environmentFiles = [
              config.sops.templates."netbird-proxy.env".path
            ];
            volumes = [
              "/var/lib/netbird/proxy-certs:/certs"
            ];
          };
        };
      }
      (import ./_dropbox-backup.nix {
        inherit config pkgs;
        serviceName = "netbird-dns-dropbox-backup";
        templateName = "netbird-dns-backup.env";
        user = "root";
        remoteDir = "netbird-dns";
        prepareScript = ''
          BACKUP_DIR="/var/backup/netbird-dns"
          ARCHIVE_DIR="$BACKUP_DIR/archives"
          mkdir -p "$ARCHIVE_DIR"

          TIMESTAMP=$(${pkgs.coreutils}/bin/date +"%Y-%m-%dT%H-%M-%S")
          ARCHIVE_PATH="$ARCHIVE_DIR/netbird-dns-backup-$TIMESTAMP.tar.gz"

          ${pkgs.util-linux}/bin/runuser -u postgres -- ${config.services.postgresql.package}/bin/pg_dump atuin > /var/backup/atuin/atuin.sql

          ${pkgs.gnutar}/bin/tar -czf "$ARCHIVE_PATH" \
            --ignore-failed-read \
            /var/lib/netbird \
            /var/lib/technitium/dns \
            /var/backup/atuin
        '';
        sourcePathExpr = ''"$ARCHIVE_PATH"'';
        localPruneScript = ''
          ${pkgs.findutils}/bin/find "$ARCHIVE_DIR" -name "netbird-dns-backup-*.tar.gz" -mtime +30 -delete
        '';
      })
    ];
}
