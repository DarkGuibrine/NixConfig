{ config, ... }:
let
  inherit (config) inventory;
in
{
  flake.modules.nixos.omega =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      netbirdNet = config.virtualisation.quadlet.networks.netbird.ref;
    in
    lib.mkMerge [
      {
        sops = {
          secrets."netbird/proxy_token" = { };

          templates."netbird-proxy.env".content = ''
            NB_PROXY_TOKEN=${config.sops.placeholder."netbird/proxy_token"}
          '';
        };

        systemd.timers.netbird-dns-dropbox-backup = {
          description = "Daily backup of NetBird Server and Technitium DNS state to Proton Drive and Dropbox";
          wantedBy = [ "timers.target" ];
          timerConfig = {
            OnCalendar = "04:15";
            Persistent = true;
          };
        };

        virtualisation.quadlet.containers = {
          netbird-server = {
            autoStart = true;
            unitConfig = {
              After = [ "dns-server.service" ];
              Requires = [ "dns-server.service" ];
              OnFailure = "backup-failure-notify@%n.service";
            };
            containerConfig = {
              image = "docker.io/netbirdio/netbird-server:latest";
              pull = "missing";
              autoUpdate = "registry";
              noNewPrivileges = true;
              dropCapabilities = [ "ALL" ];
              addCapabilities = [ "NET_BIND_SERVICE" ];
              healthCmd = "bash -c 'exec 3<>/dev/tcp/127.0.0.1/80'";
              healthInterval = "30s";
              healthTimeout = "10s";
              healthRetries = 3;
              healthStartPeriod = "15s";
              healthOnFailure = "restart";
              networks = [ netbirdNet ];
              ip = "172.30.0.2";
              dns = [ "172.30.0.53" ];
              publishPorts = [ "3478:3478/udp" ];
              exec = [
                "--config"
                "/etc/netbird/config.yaml"
              ];
              volumes = [
                "/var/lib/netbird/data:/var/lib/netbird"
                "/var/lib/netbird/config.yaml:/etc/netbird/config.yaml:ro"
              ];
            };
          };

          netbird-dashboard = {
            autoStart = true;
            unitConfig = {
              After = [ "dns-server.service" ];
              Requires = [ "dns-server.service" ];
              OnFailure = "backup-failure-notify@%n.service";
            };
            containerConfig = {
              image = "docker.io/netbirdio/dashboard:latest";
              pull = "missing";
              autoUpdate = "registry";
              noNewPrivileges = true;
              dropCapabilities = [ "ALL" ];
              addCapabilities = [
                "NET_BIND_SERVICE"
                "CHOWN"
                "SETUID"
                "SETGID"
                "DAC_OVERRIDE"
              ];
              healthCmd = "wget -q -O /dev/null http://127.0.0.1/ || exit 1";
              healthInterval = "30s";
              healthTimeout = "10s";
              healthRetries = 3;
              healthStartPeriod = "15s";
              healthOnFailure = "restart";
              networks = [ netbirdNet ];
              ip = "172.30.0.3";
              dns = [ "172.30.0.53" ];
              environments = {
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
          };

          netbird-proxy = {
            autoStart = true;
            unitConfig = {
              After = [
                "dns-server.service"
                "netbird-server.service"
              ];
              Requires = [
                "dns-server.service"
                "netbird-server.service"
              ];
              OnFailure = "backup-failure-notify@%n.service";
            };
            containerConfig = {
              image = "docker.io/netbirdio/reverse-proxy:latest";
              pull = "missing";
              autoUpdate = "registry";
              noNewPrivileges = true;
              dropCapabilities = [ "ALL" ];
              networks = [ netbirdNet ];
              ip = "172.30.0.5";
              dns = [ "172.30.0.53" ];
              environments = {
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
                NB_PROXY_TRUSTED_PROXIES = "172.30.0.0/24";
              };
              environmentFiles = [
                config.sops.templates."netbird-proxy.env".path
              ];
              volumes = [
                "/var/lib/netbird/proxy-certs:/certs"
              ];
            };
          };
        };
      }
      {
        services.cloudBackup.jobs.netbird-dns-dropbox-backup = {
          templateName = "netbird-dns-backup.env";
          user = "root";
          remoteDir = "netbird-dns";
          prepareScript = ''
            umask 0077
            BACKUP_DIR="/var/backup/netbird-dns"
            ARCHIVE_DIR="$BACKUP_DIR/archives"
            install -d -m 0700 /var/backup/atuin "$ARCHIVE_DIR"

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
        };
      }
    ];
}
