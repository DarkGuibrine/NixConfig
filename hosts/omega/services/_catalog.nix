# Catálogo único de serviços HTTP expostos pelo Traefik no `omega`.
# Consumido por `traefik.nix`, `gatus.nix` e `glance.nix` para evitar duplicação
# de subdomínios, portas de backend e endpoints de healthcheck.
# Prefixo `_` mantém o arquivo fora do auto-import do `import-tree`.
{ domain, netbirdIps }:
let
  defaultHttpsConditions = [
    "[STATUS] == 200"
    "[CERTIFICATE_EXPIRATION] > 168h"
  ];
in
[
  {
    id = "darkgui-site";
    title = "Site";
    gatusName = "Site (darkgui.com.br)";
    subdomain = "www";
    rule = "Host(`${domain}`) || Host(`www.${domain}`)";
    backend = "http://127.0.0.1:8095";
    healthPath = "/healthz";
    gatusGroup = "Core Services";
    gatusConditions = defaultHttpsConditions;
    glanceUrl = "https://${domain}";
    glanceIcon = "si:nixos";
    inGatus = true;
    inGlance = true;
  }
  {
    id = "vaultwarden";
    title = "Vaultwarden";
    subdomain = "vault";
    backend = "http://127.0.0.1:8080";
    healthPath = "/alive";
    gatusGroup = "Core Services";
    gatusConditions = defaultHttpsConditions;
    glanceIcon = "si:bitwarden";
    inGatus = true;
    inGlance = true;
  }
  {
    id = "forgejo";
    title = "Forgejo";
    gatusName = "Forgejo (Web & API)";
    subdomain = "git";
    backend = "http://127.0.0.1:3000";
    healthPath = "/api/healthz";
    gatusGroup = "Core Services";
    gatusConditions = defaultHttpsConditions;
    glanceIcon = "si:forgejo";
    inGatus = true;
    inGlance = true;
  }
  {
    id = "searxng";
    title = "SearXNG";
    subdomain = "searxng";
    backend = "http://127.0.0.1:8888";
    wt0Only = true;
    healthPath = "/healthz";
    gatusGroup = "Core Services";
    gatusConditions = defaultHttpsConditions;
    glanceIcon = "si:searxng";
    inGatus = true;
    inGlance = true;
  }
  {
    id = "gatus";
    title = "Gatus";
    subdomain = "status";
    backend = "http://127.0.0.1:3001";
    glanceIcon = "si:statuspage";
    inGatus = false;
    inGlance = true;
  }
  {
    id = "beszel";
    title = "Beszel";
    gatusName = "Beszel (Métricas)";
    subdomain = "metrics";
    backend = "http://127.0.0.1:8090";
    wt0Only = true;
    healthPath = "/api/health";
    gatusGroup = "Core Services";
    gatusConditions = defaultHttpsConditions;
    glanceIcon = "si:grafana";
    inGatus = true;
    inGlance = true;
  }
  {
    id = "grafana";
    title = "Grafana";
    gatusName = "Grafana (Observabilidade)";
    subdomain = "grafana";
    backend = "http://127.0.0.1:3003";
    wt0Only = true;
    healthPath = "/api/health";
    gatusGroup = "Core Services";
    gatusConditions = defaultHttpsConditions;
    glanceIcon = "si:grafana";
    inGatus = true;
    inGlance = true;
  }
  {
    id = "ntfy";
    title = "ntfy";
    gatusName = "ntfy (Push Notifications)";
    subdomain = "ntfy";
    backend = "http://127.0.0.1:2586";
    wt0Only = true;
    healthPath = "/v1/health";
    gatusGroup = "Core Services";
    gatusConditions = defaultHttpsConditions;
    glanceIcon = "si:ntfy";
    inGatus = true;
    inGlance = true;
  }
  {
    id = "netbird-dashboard";
    title = "NetBird";
    gatusName = "NetBird Dashboard";
    subdomain = "netbird";
    backend = "http://172.30.0.3:80";
    gatusGroup = "Rede & DNS";
    gatusConditions = defaultHttpsConditions;
    glanceIcon = "si:wireguard";
    inGatus = true;
    inGlance = true;
  }
  {
    id = "technitium";
    title = "Technitium DNS";
    gatusName = "Technitium DNS (Web)";
    subdomain = "dns";
    backend = "http://172.30.0.53:5380";
    wt0Only = true;
    authRateLimit = true;
    gatusGroup = "Rede & DNS";
    gatusConditions = [
      "[STATUS] < 400"
      "[CERTIFICATE_EXPIRATION] > 168h"
    ];
    glanceIcon = "si:adguard";
    inGatus = true;
    inGlance = true;
  }
  {
    id = "glance";
    title = "Glance";
    gatusName = "Glance (Dashboard)";
    subdomain = "home";
    backend = "http://127.0.0.1:8091";
    gatusGroup = "Core Services";
    gatusConditions = defaultHttpsConditions;
    inGatus = true;
    inGlance = false;
  }
  {
    id = "miniflux";
    title = "Miniflux";
    gatusName = "Miniflux (RSS)";
    subdomain = "rss";
    backend = "http://127.0.0.1:8092";
    healthPath = "/healthcheck";
    gatusGroup = "Core Services";
    gatusConditions = defaultHttpsConditions;
    glanceIcon = "si:rss";
    inGatus = true;
    inGlance = true;
  }
  {
    id = "karakeep";
    title = "Karakeep";
    gatusName = "Karakeep (Links)";
    subdomain = "links";
    backend = "http://127.0.0.1:3002";
    gatusGroup = "Core Services";
    gatusConditions = defaultHttpsConditions;
    glanceIcon = "si:bookmark";
    inGatus = true;
    inGlance = true;
  }
  # Immich desativado temporariamente no Alfa; ao reativar em `hosts/alfa/services/immich.nix`,
  # restaurar esta entrada apontando para `http://${alfaIp}:2283`.
  {
    id = "oxicloud";
    title = "OxiCloud";
    gatusName = "OxiCloud (Arquivos)";
    subdomain = "cloud";
    # Mantém os hostnames do WebDAV anterior como aliases apenas para endpoints DAV
    # (`/webdav/`, `/caldav/`, `/carddav/`, `/remote.php/dav/`); a UI web redireciona para `cloud.*`.
    rule = "Host(`cloud.${domain}`) || Host(`webdav.${domain}`) || Host(`dav.${domain}`)";
    backend = "http://127.0.0.1:8086";
    # Respostas parciais (ranges) do WebDAV não devem ser comprimidas, e o burst do
    # rate-limit global do Traefik estrangula sync DAV/chunks/miniaturas; o OxiCloud
    # aplica rate-limit próprio por rota usando `OXICLOUD_TRUST_PROXY_CIDR`.
    compress = false;
    rateLimit = false;
    healthPath = "/ready";
    gatusGroup = "Core Services";
    gatusConditions = defaultHttpsConditions;
    glanceIcon = "si:nextcloud";
    inGatus = true;
    inGlance = true;
  }
  {
    id = "backrest";
    title = "Backrest";
    gatusName = "Backrest (Restic UI)";
    subdomain = "backups";
    backend = "http://127.0.0.1:9898";
    healthPath = "/readyz";
    wt0Only = true;
    gatusGroup = "Core Services";
    gatusConditions = [
      "[STATUS] < 400"
      "[CERTIFICATE_EXPIRATION] > 168h"
    ];
    glanceIcon = "si:restic";
    inGatus = true;
    inGlance = true;
  }
  {
    id = "punktfunk";
    title = "Punktfunk";
    subdomain = "punktfunk";
    # Console do host Punktfunk no Alfa; certificado autoassinado, por isso o
    # `serversTransport` dedicado com `insecureSkipVerify` no Traefik.
    backend = "https://${netbirdIps.alfa}:47992";
    serversTransport = "punktfunk";
    wt0Only = true;
    glanceIcon = "si:steam";
    inGatus = false;
    inGlance = true;
  }
]
