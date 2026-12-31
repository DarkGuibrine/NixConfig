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
      # Apenas loopback, bridge Podman e malha NetBird. Não inclua 10/8, 172.16/12
      # ou 192.168/16: numa VPS isso pode abrir recursão para a rede interna do provedor.
      # IPv6 fica em modo Enabled (usa quando necessário, sem preferir) — ver ipv6Mode.
      recursionAcl = "127.0.0.0/8,172.30.0.0/24,${inventory.netbirdCidr},::1/128,fc00::/7,fe80::/10";

      blockListUrls = [
        "https://hagezi-mirror.dnsbunker.org/wildcard/pro.plus-onlydomains.txt" # HaGeZi Multi PRO++
        "https://hagezi-mirror.dnsbunker.org/wildcard/tif-onlydomains.txt" # HaGeZi Threat Intelligence Feeds
        "https://hagezi-mirror.dnsbunker.org/wildcard/doh-onlydomains.txt" # HaGeZi Encrypted DNS
        "https://hagezi-mirror.dnsbunker.org/wildcard/gambling-onlydomains.txt" # HaGeZi Gambling
        "https://hagezi-mirror.dnsbunker.org/wildcard/native.tiktok-onlydomains.txt" # HaGeZi TikTok Tracker
        "https://hagezi-mirror.dnsbunker.org/wildcard/native.tiktok.extended-onlydomains.txt" # HaGeZi TikTok Extended Tracker
        "https://hagezi-mirror.dnsbunker.org/wildcard/native.amazon-onlydomains.txt" # HaGeZi Amazon Tracker
        "https://hagezi-mirror.dnsbunker.org/wildcard/native.apple-onlydomains.txt" # HaGeZi Apple Tracker
        "https://hagezi-mirror.dnsbunker.org/wildcard/native.huawei-onlydomains.txt" # HaGeZi Huawei Tracker
        "https://hagezi-mirror.dnsbunker.org/wildcard/native.winoffice-onlydomains.txt" # HaGeZi Microsoft Tracker
        "https://hagezi-mirror.dnsbunker.org/wildcard/native.samsung-onlydomains.txt" # HaGeZi Samsung Tracker
        "https://hagezi-mirror.dnsbunker.org/wildcard/native.lgwebos-onlydomains.txt" # HaGeZi LG webOS Tracker
        "https://hagezi-mirror.dnsbunker.org/wildcard/native.roku-onlydomains.txt" # HaGeZi Roku Tracker
        "https://hagezi-mirror.dnsbunker.org/wildcard/native.vivo-onlydomains.txt" # HaGeZi Vivo Tracker
        "https://hagezi-mirror.dnsbunker.org/wildcard/native.oppo-realme-onlydomains.txt" # HaGeZi OPPO & Realme Tracker
        "https://hagezi-mirror.dnsbunker.org/wildcard/native.xiaomi-onlydomains.txt" # HaGeZi Xiaomi Tracker
      ];

      # Exceções (Allowed Zone) para evitar falsos positivos comuns do HaGeZi Multi PRO++
      allowedZones = [
        "app.link"
        "bnc.lt"
        "onelink.me"
        "adj.st"
        "adjust.com"
        "page.link"
        "goo.gl"
        "sng.link"
        "googleadservices.com"
        "adservice.google.com"
        "t.co"
        "click.redditmail.com"
        "s.youtube.com"
        "video-stats.l.google.com"
        "connectivitycheck.gstatic.com"
        "clients3.google.com"
        "msftconnecttest.com"
        "login.live.com"
        "acctcdn.msauth.net"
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
            curl -fsS -K - -X POST "$API_URL/user/logout" <<EOF >/dev/null 2>&1 || true
        header = "Authorization: Bearer $TOKEN"
        EOF
          fi
        }
        trap cleanup EXIT

        ADMIN_PASS_ESC=''${ADMIN_PASS//\\/\\\\}
        ADMIN_PASS_ESC=''${ADMIN_PASS_ESC//\"/\\\"}
        LOGIN_RESP=$(curl -fsS -K - -X POST "$API_URL/user/login" --data-urlencode "user=admin" <<EOF
        data-urlencode = "pass=$ADMIN_PASS_ESC"
        EOF
        )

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
          resp=$(curl -fsS -K - -X POST "$API_URL/$endpoint" "$@" <<EOF
        header = "Authorization: Bearer $TOKEN"
        EOF
          )
          if [ "$(echo "$resp" | jq -r '.status // empty')" != "ok" ]; then
            echo "Erro na API Technitium ($endpoint): $resp" >&2
            return 1
          fi
          echo "$resp"
        }

        PREV_DNSSEC=$(curl -fsS -H "Authorization: Bearer $TOKEN" "$API_URL/settings/get" | jq -r '.response.dnssecValidation // false')

        api_post "settings/set" \
          --data-urlencode "dnsServerDomain=dns.${inventory.domain}" \
          --data-urlencode "ipv6Mode=Enabled" \
          --data-urlencode "loggingType=File" \
          --data-urlencode "logQueries=false" \
          --data-urlencode "useLocalTime=true" \
          --data-urlencode "maxLogFileDays=14" \
          --data-urlencode "enableInMemoryStats=false" \
          --data-urlencode "maxStatFileDays=30" \
          --data-urlencode "enableDnsOverHttp=true" \
          --data-urlencode "dnsOverHttpPort=80" \
          --data-urlencode "dnsOverHttpRealIpHeader=X-Forwarded-For" \
          --data-urlencode "dnsReverseProxyNetworkACL=172.30.0.1/32,fd00:172:30::1/128,127.0.0.0/8,::1/128" \
          --data-urlencode "webServiceReverseProxyAddresses=172.30.0.1/32,fd00:172:30::1/128,127.0.0.0/8,::1/128" \
          --data-urlencode "webServiceRealIpHeader=X-Forwarded-For" \
          --data-urlencode "recursion=UseSpecifiedNetworkACL" \
          --data-urlencode "recursionNetworkACL=${recursionAcl}" \
          --data-urlencode "randomizeName=false" \
          --data-urlencode "qnameMinimization=true" \
          --data-urlencode "locallyServedDnsZones=true" \
          --data-urlencode "dnssecValidation=true" \
          --data-urlencode "eDnsClientSubnet=false" \
          --data-urlencode "saveCache=true" \
          --data-urlencode "cacheMaximumEntries=250000" \
          --data-urlencode "cacheMinimumRecordTtl=60" \
          --data-urlencode "cacheMaximumRecordTtl=86400" \
          --data-urlencode "cacheNegativeRecordTtl=60" \
          --data-urlencode "cacheFailureRecordTtl=60" \
          --data-urlencode "serveStale=true" \
          --data-urlencode "serveStaleTtl=259200" \
          --data-urlencode "serveStaleAnswerTtl=30" \
          --data-urlencode "serveStaleResetTtl=30" \
          --data-urlencode "serveStaleMaxWaitTime=0" \
          --data-urlencode "enableCachePrefetch=true" \
          --data-urlencode "cachePrefetchEligibility=10" \
          --data-urlencode "cachePrefetchTrigger=10" \
          --data-urlencode "forwarders=false" \
          --data-urlencode "resolverRetries=2" \
          --data-urlencode "resolverTimeout=1500" \
          --data-urlencode "resolverConcurrency=2" \
          --data-urlencode "resolverMaxStackCount=16" \
          --data-urlencode "maxConcurrentResolutionsPerCore=100" \
          --data-urlencode "clientTimeout=4000" \
          --data-urlencode "udpSendBufferSizeKB=4096" \
          --data-urlencode "udpReceiveBufferSizeKB=4096" \
          --data-urlencode "dnsAppsEnableAutomaticUpdate=false" \
          --data-urlencode "enableBlocking=true" \
          --data-urlencode "allowTxtBlockingReport=true" \
          --data-urlencode "blockingType=NxDomain" \
          --data-urlencode "blockingAnswerTtl=30" \
          --data-urlencode "blockListUpdateIntervalHours=8" \
          --data-urlencode "blockListUrls=${lib.concatStringsSep "," blockListUrls}" >/dev/null

        if [ "$PREV_DNSSEC" != "true" ]; then
          api_post "cache/flush" >/dev/null || true
        fi

        api_post "allowed/import" \
          --data-urlencode "allowedZones=${lib.concatStringsSep "," allowedZones}" >/dev/null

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

        api_post "zones/records/add" \
          --data-urlencode "zone=${inventory.domain}" \
          --data-urlencode "domain=${inventory.domain}" \
          --data-urlencode "type=FWD" \
          --data-urlencode "protocol=Udp" \
          --data-urlencode "forwarder=this-server" \
          --data-urlencode "dnssecValidation=true" \
          --data-urlencode "overwrite=true" >/dev/null

        api_post "zones/records/add" \
          --data-urlencode "zone=${inventory.domain}" \
          --data-urlencode "domain=netbird.${inventory.domain}" \
          --data-urlencode "type=FWD" \
          --data-urlencode "protocol=Udp" \
          --data-urlencode "forwarder=this-server" \
          --data-urlencode "dnssecValidation=true" \
          --data-urlencode "overwrite=true" >/dev/null

        api_post "zones/records/add" \
          --data-urlencode "zone=${inventory.domain}" \
          --data-urlencode "domain=*.${inventory.domain}" \
          --data-urlencode "type=A" \
          --data-urlencode "ipAddress=${inventory.netbirdIps.omega}" \
          --data-urlencode "ttl=300" \
          --data-urlencode "overwrite=true" \
          --data-urlencode "comments=Wildcard Split-Horizon NetBird (NixOS)" >/dev/null

        api_post "zones/records/add" \
          --data-urlencode "zone=${inventory.domain}" \
          --data-urlencode "domain=omega.${inventory.domain}" \
          --data-urlencode "type=A" \
          --data-urlencode "ipAddress=${inventory.netbirdIps.omega}" \
          --data-urlencode "ttl=300" \
          --data-urlencode "ptr=true" \
          --data-urlencode "createPtrZone=true" \
          --data-urlencode "overwrite=true" \
          --data-urlencode "comments=Split-Horizon NetBird (NixOS)" >/dev/null

        api_post "zones/records/add" \
          --data-urlencode "zone=${inventory.domain}" \
          --data-urlencode "domain=alfa.${inventory.domain}" \
          --data-urlencode "type=A" \
          --data-urlencode "ipAddress=${inventory.netbirdIps.alfa}" \
          --data-urlencode "ttl=300" \
          --data-urlencode "ptr=true" \
          --data-urlencode "createPtrZone=true" \
          --data-urlencode "overwrite=true" \
          --data-urlencode "comments=Split-Horizon NetBird (NixOS)" >/dev/null

        ROOT_ZONE_TYPE=$(echo "$ZONES_RESP" | jq -r '.response.zones[]? | select(.name == "" or .name == ".") | .type // empty')
        if [ -z "$ROOT_ZONE_TYPE" ]; then
          api_post "zones/create" \
            --data-urlencode "zone=." \
            --data-urlencode "type=Secondary" \
            --data-urlencode "primaryNameServerAddresses=192.0.47.132,192.0.32.132,199.9.14.201,192.33.4.12,199.7.91.13,192.5.5.241,192.112.36.4,193.0.14.129" \
            --data-urlencode "zoneTransferProtocol=Tcp" \
            --data-urlencode "validateZone=true" >/dev/null || echo "Aviso: falha ao criar Secondary ROOT Zone (RFC 8806); mantendo root hints." >&2
        fi
      '';
    in
    {
      sops = {
        secrets."technitium/admin_password" = { };

        templates."technitium.env".content = ''
          DNS_SERVER_ADMIN_PASSWORD=${config.sops.placeholder."technitium/admin_password"}
        '';
      };

      services.logrotate.settings.technitium = {
        files = "/var/log/technitium/dns/*.log";
        frequency = "daily";
        rotate = 14;
        compress = true;
        delaycompress = true;
        missingok = true;
        notifempty = true;
        copytruncate = true;
        su = "root root";
      };

      systemd = {
        tmpfiles.rules = [
          "d /var/lib/technitium/dns 0750 root root -"
          "d /var/log/technitium/dns 0750 root root -"
        ];

        services.technitium-provision = {
          description = "Provision Technitium DNS settings, blocklists and Split-Horizon zone declaratively";
          wantedBy = [ "multi-user.target" ];
          after = [ "dns-server.service" ];
          requires = [ "dns-server.service" ];
          partOf = [ "dns-server.service" ];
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
            NoNewPrivileges = true;
            PrivateTmp = true;
            ProtectHome = true;
            ProtectSystem = "strict";
            ExecStart = technitiumProvisionScript;
          };
        };
      };

      # `pull = "missing"` evita deadlock de DNS no boot; o timer do Podman
      # atualiza a tag `latest` às 04:00 via `AutoUpdate=registry`.
      virtualisation.quadlet.containers.dns-server = {
        autoStart = true;
        unitConfig.OnFailure = "backup-failure-notify@%n.service";
        containerConfig = {
          image = "docker.io/technitium/dns-server:latest";
          pull = "missing";
          autoUpdate = "registry";
          noNewPrivileges = true;
          dropCapabilities = [ "ALL" ];
          addCapabilities = [ "NET_BIND_SERVICE" ];
          networks = [ config.virtualisation.quadlet.networks.netbird.ref ];
          ip = "172.30.0.53";
          ip6 = "fd00:172:30::53";
          sysctl = {
            "net.ipv4.ip_local_port_range" = "1024 65535";
          };
          publishPorts = [
            "${inventory.netbirdIps.omega}:53:53/udp"
            "${inventory.netbirdIps.omega}:53:53/tcp"
          ];
          healthCmd = "curl -fsS http://127.0.0.1:5380/api/dnsClient/healthCheck | grep -q '\"status\":\"ok\"'";
          healthInterval = "30s";
          healthTimeout = "10s";
          healthRetries = 3;
          healthStartPeriod = "15s";
          healthOnFailure = "restart";
          environments = {
            TZ = "America/Bahia";
            DNS_SERVER_DOMAIN = "dns.${inventory.domain}";
            DNS_SERVER_LOG_FOLDER_PATH = "/var/log/technitium/dns";
            DNS_SERVER_LOG_USING_LOCAL_TIME = "true";
            # Enabled = usa IPv6 quando necessário, sem preferi-lo.
            DNS_SERVER_IPV6_MODE = "Enabled";
            DNS_SERVER_RECURSION = "UseSpecifiedNetworkACL";
            DNS_SERVER_RECURSION_NETWORK_ACL = recursionAcl;
            DNS_SERVER_ENABLE_BLOCKING = "true";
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
      };
    };
}
