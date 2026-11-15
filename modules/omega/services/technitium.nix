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
      # Inclui faixas IPv6 locais/ULA (::1, fc00::/7 do NetBird e fe80::/10) além das IPv4 privadas;
      # preferIPv6 permanece false pois o egress IPv6 externo do omega sofre timeout.
      recursionAcl = "127.0.0.0/8,10.0.0.0/8,172.16.0.0/12,192.168.0.0/16,${inventory.netbirdCidr},::1/128,fc00::/7,fe80::/10";

      blockListUrls = [
        "https://raw.githubusercontent.com/hagezi/dns-blocklists/main/wildcard/pro.plus-onlydomains.txt" # HaGeZi Multi PRO++ (Base principal + telemetria de SO/apps + fake + popupads)
        "https://raw.githubusercontent.com/hagezi/dns-blocklists/main/wildcard/tif-onlydomains.txt" # HaGeZi Threat Intelligence Feeds (Malware, phishing, C2, ransomware)
        "https://raw.githubusercontent.com/hagezi/dns-blocklists/main/wildcard/doh-onlydomains.txt" # HaGeZi Encrypted DNS (Bloqueio de bypass via DoH/DoT públicos)
        "https://raw.githubusercontent.com/hagezi/dns-blocklists/main/wildcard/gambling-onlydomains.txt" # HaGeZi Gambling (Casas de apostas e cassinos)
      ];

      # Exceções (Allowed Zone) para evitar falsos positivos comuns do HaGeZi Multi PRO++
      # em deep links mobile, resultados patrocinados de busca, histórico do YouTube e captive portals.
      allowedZones = [
        # Deep links mobile e atribuição de apps (bancos, entregas, varejo no Android/iOS)
        "app.link"
        "bnc.lt"
        "onelink.me"
        "adj.st"
        "adjust.com"
        "page.link"
        "goo.gl"
        "sng.link"
        # Links patrocinados (Google Shopping / Search Ads) e redirecionadores sociais/e-mail
        "googleadservices.com"
        "adservice.google.com"
        "t.co"
        "click.redditmail.com"
        # Histórico de exibição do YouTube
        "s.youtube.com"
        "video-stats.l.google.com"
        # Verificação de conectividade (Captive Portal Android / Linux / Proton) e Auth Microsoft/Xbox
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
          --data-urlencode "dnsOverHttpRealIpHeader=X-Forwarded-For" \
          --data-urlencode "reverseProxyNetworkACL=172.30.0.1/32,127.0.0.0/8,::1/128" \
          --data-urlencode "webServiceReverseProxyAddresses=172.30.0.1/32,127.0.0.0/8,::1/128" \
          --data-urlencode "dnsReverseProxyNetworkACL=172.30.0.1/32,127.0.0.0/8,::1/128" \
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
          --data-urlencode "cacheMinimumRecordTtl=60" \
          --data-urlencode "cacheMaximumRecordTtl=604800" \
          --data-urlencode "cacheNegativeRecordTtl=300" \
          --data-urlencode "cacheFailureRecordTtl=10" \
          --data-urlencode "serveStale=true" \
          --data-urlencode "serveStaleTtl=259200" \
          --data-urlencode "serveStaleAnswerTtl=30" \
          --data-urlencode "serveStaleResetTtl=30" \
          --data-urlencode "serveStaleMaxWaitTime=1800" \
          --data-urlencode "enableCachePrefetch=true" \
          --data-urlencode "cachePrefetchEligibility=2" \
          --data-urlencode "cachePrefetchTrigger=9" \
          --data-urlencode "cachePrefetchSampleIntervalInMinutes=5" \
          --data-urlencode "cachePrefetchSampleEligibilityHitsPerHour=30" \
          --data-urlencode "forwarders=false" \
          --data-urlencode "resolverRetries=3" \
          --data-urlencode "resolverTimeout=1500" \
          --data-urlencode "resolverConcurrency=3" \
          --data-urlencode "resolverMaxStackCount=16" \
          --data-urlencode "maxConcurrentResolutionsPerCore=100" \
          --data-urlencode "udpSendBufferSizeKB=2048" \
          --data-urlencode "udpReceiveBufferSizeKB=2048" \
          --data-urlencode "enableBlocking=true" \
          --data-urlencode "allowTxtBlockingReport=true" \
          --data-urlencode "blockingType=NxDomain" \
          --data-urlencode "blockingAnswerTtl=30" \
          --data-urlencode "blockListUpdateIntervalHours=24" \
          --data-urlencode "blockListUrls=${lib.concatStringsSep "," blockListUrls}" >/dev/null

        # Garante que os domínios de exceção (Allowed Zone) estejam presentes para o perfil Multi PRO++.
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

        # Apex usa `this-server` para manter o domínio raiz resolvendo pelo DNS público.
        api_post "zones/records/add" \
          --data-urlencode "zone=${inventory.domain}" \
          --data-urlencode "domain=${inventory.domain}" \
          --data-urlencode "type=FWD" \
          --data-urlencode "protocol=Udp" \
          --data-urlencode "forwarder=this-server" \
          --data-urlencode "dnssecValidation=true" \
          --data-urlencode "overwrite=true" >/dev/null

        # Exceção explícita tem precedência sobre o wildcard para não quebrar o bootstrap do túnel NetBird.
        api_post "zones/records/add" \
          --data-urlencode "zone=${inventory.domain}" \
          --data-urlencode "domain=netbird.${inventory.domain}" \
          --data-urlencode "type=FWD" \
          --data-urlencode "protocol=Udp" \
          --data-urlencode "forwarder=this-server" \
          --data-urlencode "dnssecValidation=true" \
          --data-urlencode "overwrite=true" >/dev/null

        # Wildcard garante Split-Horizon automático para qualquer novo serviço hospedado no omega.
        api_post "zones/records/add" \
          --data-urlencode "zone=${inventory.domain}" \
          --data-urlencode "domain=*.${inventory.domain}" \
          --data-urlencode "type=A" \
          --data-urlencode "ipAddress=${inventory.netbirdIps.omega}" \
          --data-urlencode "ttl=300" \
          --data-urlencode "overwrite=true" \
          --data-urlencode "comments=Wildcard Split-Horizon NetBird (NixOS)" >/dev/null

        # Registros explícitos para os hosts criam zonas PTR reversas automáticas (in-addr.arpa).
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

      systemd = {
        tmpfiles.rules = [
          "d /var/lib/technitium/dns 0750 root root -"
          "d /var/log/technitium/dns 0750 root root -"
        ];

        services.technitium-provision = {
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
            NoNewPrivileges = true;
            PrivateTmp = true;
            ProtectHome = true;
            ProtectSystem = "strict";
            ExecStart = technitiumProvisionScript;
          };
        };
      };

      virtualisation.oci-containers.containers.dns-server = {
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
        ];
        environment = {
          TZ = "America/Bahia";
          DNS_SERVER_DOMAIN = "dns.${inventory.domain}";
          DNS_SERVER_LOG_FOLDER_PATH = "/var/log/technitium/dns";
          DNS_SERVER_LOG_USING_LOCAL_TIME = "true";
          DNS_SERVER_PREFER_IPV6 = "false";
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
}
