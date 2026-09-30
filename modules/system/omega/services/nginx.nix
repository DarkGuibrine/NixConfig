# Nginx nativo como porta de entrada única (substitui o container
# `netbird-traefik`).
#
# Por que nginx e não Traefik:
#   * o módulo `services.netbird.server` do nixpkgs já sabe gerar o vhost
#     completo (/api, gRPC do management, gRPC do signal, SPA do dashboard);
#   * o certificado é resolvido pelo ACME nativo (`services.nginx.enableACME`),
#     sem acme.json para gerenciar.
#
# Por que não `services.traefik`: os módulos natives (netbird, wiki-js,
# home-assistant...) documentam e testam integração com nginx; no Traefik
# cada vhost vira router escrito à mão e qualquer rota nova é uma chance de
# alguém tropeçar no roteamento.
#
# Todos os backends escutam em 127.0.0.1; a única porta pública do host é
# 80/443 (ver firewall.nix).
{
  lib,
  config,
  ...
}:

let
  inherit (lib) mkIf mkMerge;

  cfg = config.selfHost;

  domains = {
    vault = "vault.darkgui.com.br";
    searxng = "searxng.darkgui.com.br";
    dns = "dns.darkgui.com.br";
    netbird = "netbird.darkgui.com.br";
    code = "code.darkgui.com.br";
    forgejo = "git.darkgui.com.br";
    anime = "anime.darkgui.com.br";
  };

  # Vhost simples: ACME + proxy TLS de `/` para um backend em 127.0.0.1.
  mkProxy =
    domain: upstream:
    {
      enableACME = true;
      forceSSL = true;
      locations."/" = {
        proxyPass = upstream;
        extraConfig = ''
          proxy_set_header Host $host;
          proxy_set_header X-Real-IP $remote_addr;
          proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
          proxy_set_header X-Forwarded-Proto $scheme;
          proxy_http_version 1.1;
          proxy_set_header Upgrade $http_upgrade;
          proxy_set_header Connection $connection_upgrade;

          # gRPC/WebSocket e uploads grandes não podem morrer no meio.
          proxy_read_timeout 1d;
          proxy_send_timeout 1d;
          client_max_body_size 0;
        '';
      };
    };
in
{
  config.hosts.omega.nixos = mkMerge [
    (mkIf cfg.enable.nginx {
      services.nginx = {
        enable = true;

        # HTTP/2 é OBRIGATÓRIO aqui, e não é mais implícito:
        #
        # Desde o nginx 1.25.1, `listen 443 ssl` NÃO liga HTTP/2 — o parâmetro
        # `http2` do listen foi removido e virou a diretiva `http2 on;`. Sem
        # isso o ALPN não oferece h2, e o cliente NetBird, que fala gRPC
        # (h2) com o signal, morre no handshake com
        # "authentication handshake failed: EOF" e a malha inteira cai.
        commonHttpConfig = ''
          http2 on;
        '';

        virtualHosts = {
          # --- DNS / Technitium ---------------------------------------------
          ${domains.dns} = mkIf cfg.enable.technitium (mkProxy domains.dns "http://127.0.0.1:5380");

          # --- Vaultwarden ---------------------------------------------------
          ${domains.vault} = mkIf cfg.enable.vaultwarden (
            mkProxy domains.vault "http://127.0.0.1:${toString (config.services.vaultwarden.config.ROCKET_PORT or 8222)}"
          );

          # --- SearXNG ------------------------------------------------------
          ${domains.searxng} = mkIf cfg.enable.searxng (mkProxy domains.searxng "http://127.0.0.1:8090");

          # --- code-server --------------------------------------------------
          ${domains.code} = mkIf cfg.enable.codeServer (mkProxy domains.code "http://127.0.0.1:9443");

          # --- Forgejo ------------------------------------------------------
          ${domains.forgejo} = mkIf cfg.enable.forgejo (mkProxy domains.forgejo "http://127.0.0.1:3000");

          # --- Seanime ------------------------------------------------------
          ${domains.anime} = mkIf cfg.enable.seanime (mkProxy domains.anime "http://127.0.0.1:43211");
        };
      };

      # Contato dos certificados (option global do ACME do NixOS, não do nginx).
      security.acme = {
        acceptTerms = true;
        defaults.email = cfg.acmeEmail;
      };
    })
  ];
}
