{
  hosts.omega.nixos =
    {
      config,
      inventory,
      lib,
      pkgs,
      ...
    }:
    let
      omegaSubdomains = [
        "home"
        "status"
        "metrics"
        "ntfy"
        "vault"
        "git"
        "searxng"
        "rss"
        "links"
        "dns"
        "photos"
        "omega"
      ];

      # Variáveis DNS_SERVER_* são lidas apenas no primeiro boot com /etc/dns vazio;
      # este script aplica o estado completo via HTTP API para manter a configuração declarativa.
      technitiumProvisionScript = pkgs.writeShellScript "technitium-provision" ''
        set -euo pipefail

        API_URL="http://172.30.0.53:5380/api"
        ADMIN_PASS=$(< "${config.sops.secrets."technitium/admin_password".path}")

        ready=0
        for _ in $(seq 1 30); do
          if curl -sS --max-time 2 "$API_URL/user/login" | jq -e '.status' >/dev/null 2>&1; then
            ready=1
            break
          fi
          sleep 2
        done

        if [ "$ready" -ne 1 ]; then
          echo "Erro: API do Technitium DNS não respondeu em $API_URL após 60s." >&2
          exit 1
        fi

        TOKEN=""
        cleanup() {
          if [ -n "$TOKEN" ]; then
            curl -fsS -X POST "$API_URL/user/logout" \
              -H "Authorization: Bearer $TOKEN" >/dev/null 2>&1 || true
          fi
        }
        trap cleanup EXIT

        LOGIN_RESP=$(curl -fsS -X POST "$API_URL/user/login" \
          --data-urlencode "user=admin" \
          --data-urlencode "pass=$ADMIN_PASS")

        if [ "$(echo "$LOGIN_RESP" | jq -r '.status // empty')" != "ok" ]; then
          echo "Erro ao autenticar no Technitium DNS: $LOGIN_RESP" >&2
          exit 1
        fi

        TOKEN=$(echo "$LOGIN_RESP" | jq -r '.token // empty')
        if [ -z "$TOKEN" ]; then
          echo "Erro: token vazio retornado pelo Technitium DNS." >&2
          exit 1
        fi

        api_post() {
          local endpoint="$1"
          shift
          local resp
          resp=$(curl -fsS -X POST "$API_URL/$endpoint" \
            -H "Authorization: Bearer $TOKEN" \
            "$@")
          if [ "$(echo "$resp" | jq -r '.status // empty')" != "ok" ]; then
            echo "Erro na API Technitium ($endpoint): $resp" >&2
            return 1
          fi
          echo "$resp"
        }

        api_post "settings/set" \
          --data-urlencode "dnsServerDomain=dns.${inventory.domain}" \
          --data-urlencode "preferIPv6=false" \
          --data-urlencode "enableLogging=true" \
          --data-urlencode "logQueries=false" \
          --data-urlencode "useLocalTime=true" \
          --data-urlencode "maxLogFileDays=14" \
          --data-urlencode "enableInMemoryStats=true" \
          --data-urlencode "maxStatFileDays=30" \
          --data-urlencode "enableDnsOverHttp=true" \
          --data-urlencode "dnsOverHttpPort=80" \
          --data-urlencode "webServiceRealIpHeader=X-Forwarded-For" \
          --data-urlencode "recursion=UseSpecifiedNetworkACL" \
          --data-urlencode "recursionNetworkACL=127.0.0.0/8,10.0.0.0/8,172.16.0.0/12,192.168.0.0/16,${inventory.netbirdCidr}" \
          --data-urlencode "randomizeName=true" \
          --data-urlencode "qnameMinimization=true" \
          --data-urlencode "dnssecValidation=true" \
          --data-urlencode "saveCache=true" \
          --data-urlencode "serveStale=true" \
          --data-urlencode "cachePrefetchEligibility=2" \
          --data-urlencode "cachePrefetchTrigger=9" \
          --data-urlencode "cachePrefetchSampleIntervalInMinutes=5" \
          --data-urlencode "cachePrefetchSampleEligibilityHitsPerHour=30" \
          --data-urlencode "forwarderProtocol=Tls" \
          --data-urlencode "forwarders=1.1.1.1 (one.one.one.one),1.0.0.1 (one.one.one.one),9.9.9.9 (dns.quad9.net),149.112.112.112 (dns.quad9.net)" \
          --data-urlencode "concurrentForwarding=true" \
          --data-urlencode "forwarderRetries=3" \
          --data-urlencode "forwarderTimeout=1500" \
          --data-urlencode "enableBlocking=true" \
          --data-urlencode "blockListUpdateIntervalHours=24" \
          --data-urlencode "blockListUrls=https://raw.githubusercontent.com/hagezi/dns-blocklists/main/wildcard/pro.txt,https://raw.githubusercontent.com/hagezi/dns-blocklists/main/wildcard/tif.txt,https://big.oisd.nl" >/dev/null

        ZONES_RESP=$(api_post "zones/list")
        ZONE_TYPE=$(echo "$ZONES_RESP" | jq -r --arg z "${inventory.domain}" '.response.zones[]? | select(.name == $z) | .type // empty')

        if [ -n "$ZONE_TYPE" ] && [ "$ZONE_TYPE" != "Forwarder" ]; then
          api_post "zones/delete" \
            --data-urlencode "zone=${inventory.domain}" >/dev/null
          ZONE_TYPE=""
        fi

        if [ -z "$ZONE_TYPE" ]; then
          api_post "zones/create" \
            --data-urlencode "zone=${inventory.domain}" \
            --data-urlencode "type=Forwarder" \
            --data-urlencode "initializeForwarder=true" \
            --data-urlencode "protocol=Udp" \
            --data-urlencode "forwarder=this-server" \
            --data-urlencode "dnssecValidation=true" >/dev/null
        fi

        # Apex usa `this-server` para manter netbird.${inventory.domain} e registros públicos
        # resolvendo normalmente sem quebrar o bootstrap do túnel WireGuard/NetBird.
        api_post "zones/records/add" \
          --data-urlencode "zone=${inventory.domain}" \
          --data-urlencode "domain=${inventory.domain}" \
          --data-urlencode "type=FWD" \
          --data-urlencode "protocol=Udp" \
          --data-urlencode "forwarder=this-server" \
          --data-urlencode "dnssecValidation=true" \
          --data-urlencode "overwrite=true" >/dev/null

        for sub in ${lib.escapeShellArgs omegaSubdomains}; do
          api_post "zones/records/add" \
            --data-urlencode "zone=${inventory.domain}" \
            --data-urlencode "domain=$sub.${inventory.domain}" \
            --data-urlencode "type=A" \
            --data-urlencode "ipAddress=${inventory.netbirdIps.omega}" \
            --data-urlencode "ttl=300" \
            --data-urlencode "overwrite=true" \
            --data-urlencode "comments=Split-Horizon NetBird (NixOS)" >/dev/null
        done

        api_post "zones/records/add" \
          --data-urlencode "zone=${inventory.domain}" \
          --data-urlencode "domain=alfa.${inventory.domain}" \
          --data-urlencode "type=A" \
          --data-urlencode "ipAddress=${inventory.netbirdIps.alfa}" \
          --data-urlencode "ttl=300" \
          --data-urlencode "overwrite=true" \
          --data-urlencode "comments=Split-Horizon NetBird (NixOS)" >/dev/null
      '';
    in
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
          tmpfiles.rules = [
            "d /var/lib/technitium/dns 0750 root root -"
            "d /var/log/technitium/dns 0750 root root -"
          ];

          services = {
            "podman-network-netbird" = {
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

            technitium-provision = {
              description = "Provision Technitium DNS settings, blocklists and Split-Horizon zone declaratively";
              wantedBy = [ "multi-user.target" ];
              after = [ "podman-dns-server.service" ];
              requires = [ "podman-dns-server.service" ];
              partOf = [ "podman-dns-server.service" ];
              unitConfig.OnFailure = "backup-failure-notify@%n.service";
              path = with pkgs; [
                coreutils
                curl
                jq
              ];
              serviceConfig = {
                Type = "oneshot";
                RemainAfterExit = true;
                Restart = "on-failure";
                RestartSec = "10s";
                ExecStart = technitiumProvisionScript;
              };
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
              TZ = "America/Bahia";
              DNS_SERVER_DOMAIN = "dns.${inventory.domain}";
              DNS_SERVER_LOG_FOLDER_PATH = "/var/log/technitium/dns";
              DNS_SERVER_LOG_USING_LOCAL_TIME = "true";
              DNS_SERVER_PREFER_IPV6 = "false";
              DNS_SERVER_RECURSION = "UseSpecifiedNetworkACL";
              DNS_SERVER_RECURSION_NETWORK_ACL = "127.0.0.0/8, 10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16, ${inventory.netbirdCidr}";
              DNS_SERVER_ENABLE_BLOCKING = "true";
              DNS_SERVER_FORWARDER_PROTOCOL = "Tls";
              DNS_SERVER_FORWARDERS = "1.1.1.1 (one.one.one.one), 1.0.0.1 (one.one.one.one), 9.9.9.9 (dns.quad9.net), 149.112.112.112 (dns.quad9.net)";
              DNS_SERVER_OPTIONAL_PROTOCOL_DNS_OVER_HTTP = "true";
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
