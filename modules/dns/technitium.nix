# Technitium DNS nativo (systemd) no lugar do container Podman.
# Mantém o mesmo diretório de dados do container para a migração ser só um
# `chown` — ver `brain/04-ROADMAP-E-AUDITORIA`.
_: {
  nixos.technitium =
    {
      config,
      inventory,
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
        "https://raw.githubusercontent.com/hagezi/dns-blocklists/main/wildcard/pro.plus-onlydomains.txt" # HaGeZi Multi PRO++
        "https://raw.githubusercontent.com/hagezi/dns-blocklists/main/wildcard/tif-onlydomains.txt" # HaGeZi Threat Intelligence Feeds
        "https://raw.githubusercontent.com/hagezi/dns-blocklists/main/wildcard/doh-onlydomains.txt" # HaGeZi Encrypted DNS
        "https://raw.githubusercontent.com/hagezi/dns-blocklists/main/wildcard/gambling-onlydomains.txt" # HaGeZi Gambling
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

        API_URL="http://127.0.0.1:5380/api"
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
          --data-urlencode "dnsReverseProxyNetworkACL=172.30.0.1/32,127.0.0.0/8,::1/128" \
          --data-urlencode "webServiceReverseProxyAddresses=172.30.0.1/32,127.0.0.0/8,::1/128" \
          --data-urlencode "webServiceRealIpHeader=X-Forwarded-For" \
          --data-urlencode "recursion=UseSpecifiedNetworkACL" \
          --data-urlencode "recursionNetworkACL=${recursionAcl}" \
          --data-urlencode "randomizeName=true" \
          --data-urlencode "qnameMinimization=true" \
          --data-urlencode "locallyServedDnsZones=true" \
          --data-urlencode "dnssecValidation=true" \
          --data-urlencode "eDnsClientSubnet=false" \
          --data-urlencode "saveCache=true" \
          --data-urlencode "cacheMaximumEntries=250000" \
          --data-urlencode "cacheMinimumRecordTtl=30" \
          --data-urlencode "cacheMaximumRecordTtl=86400" \
          --data-urlencode "cacheNegativeRecordTtl=300" \
          --data-urlencode "cacheFailureRecordTtl=60" \
          --data-urlencode "serveStale=true" \
          --data-urlencode "serveStaleTtl=259200" \
          --data-urlencode "serveStaleAnswerTtl=30" \
          --data-urlencode "serveStaleResetTtl=30" \
          --data-urlencode "serveStaleMaxWaitTime=200" \
          --data-urlencode "enableCachePrefetch=true" \
          --data-urlencode "cachePrefetchEligibility=10" \
          --data-urlencode "cachePrefetchTrigger=30" \
          --data-urlencode "forwarders=false" \
          --data-urlencode "resolverRetries=3" \
          --data-urlencode "resolverTimeout=2000" \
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
          --data-urlencode "blockListUpdateIntervalHours=24" \
          --data-urlencode "blockListUrls=${lib.concatStringsSep "," blockListUrls}" >/dev/null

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
      '';
    in
    {
      sops = {
        secrets."technitium/admin_password" = { };

        templates."technitium.env".content = ''
          DNS_SERVER_ADMIN_PASSWORD=${config.sops.placeholder."technitium/admin_password"}
        '';
      };

      users.groups.technitium = { };
      users.users.technitium = {
        isSystemUser = true;
        group = "technitium";
        description = "Technitium DNS Server";
      };

      systemd = {
        tmpfiles.rules = [
          "d /var/lib/technitium 0750 technitium technitium -"
          "d /var/lib/technitium/dns 0750 technitium technitium -"
          "d /var/log/technitium 0750 technitium technitium -"
          "d /var/log/technitium/dns 0750 technitium technitium -"
        ];

        # Serviço nativo (antes era um quadlet Podman). Os `DNS_SERVER_*`
        # valem na criação do `dns.config`; o provisionamento abaixo aplica o
        # estado completo via API a cada boot.
        services.dns-server = {
          description = "Technitium DNS Server";
          wantedBy = [ "multi-user.target" ];
          after = [ "network.target" ];
          unitConfig.OnFailure = "backup-failure-notify@%n.service";

          environment = {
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

          serviceConfig = {
            ExecStart = "${pkgs.technitium-dns-server}/bin/technitium-dns-server /var/lib/technitium/dns";
            EnvironmentFile = config.sops.templates."technitium.env".path;
            User = "technitium";
            Group = "technitium";
            WorkingDirectory = "/var/lib/technitium/dns";
            Restart = "always";
            RestartSec = 10;
            TimeoutStopSec = 10;
            KillSignal = "SIGINT";

            # Porta 53 exige privilégio; o resto do sandbox segue o módulo do nixpkgs.
            AmbientCapabilities = [ "CAP_NET_BIND_SERVICE" ];
            CapabilityBoundingSet = [ "CAP_NET_BIND_SERVICE" ];
            LockPersonality = true;
            NoNewPrivileges = true;
            PrivateDevices = true;
            PrivateTmp = true;
            ProtectClock = true;
            ProtectControlGroups = true;
            ProtectHome = true;
            ProtectHostname = true;
            ProtectKernelLogs = true;
            ProtectKernelModules = true;
            ProtectKernelTunables = true;
            ProtectSystem = "strict";
            ReadWritePaths = [
              "/var/lib/technitium"
              "/var/log/technitium"
            ];
            RemoveIPC = true;
            RestrictAddressFamilies = "AF_INET AF_INET6 AF_UNIX AF_NETLINK";
            RestrictNamespaces = true;
            RestrictRealtime = true;
            RestrictSUIDSGID = true;
          };
        };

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
    };
}
