# Firewall do omega (nftables) — postura do stack DOCKER.
#
# REVERTIDO a 2026-09-30: os serviços voltaram aos composes de
# /home/nixos/self-host. As portas aqui são as que o compose do netbird
# publica (Traefik em 80/443, Technitium em 53, o server em 3478 e o
# reverse-proxy em 51820), e não as dos módulos NixOS.
#
# Os sysctl de forwarding e a config do daemon docker ficam em self-host.nix.
{
  lib,
  config,
  ...
}:

let
  inherit (lib) mkMerge;
in
{
  config.hosts.omega.nixos = {
    networking = {
      nftables.enable = true;

      firewall = {
        enable = true;

        # O 22 público é a rede de segurança deste ficheiro: com a NetBird
        # gerida pelo compose, qualquer erro de corte pode deixar-te sem
        # wt0. O 22 fica sempre aberto para nunca haver esse cenário.
        allowedTCPPorts = [
          22
          80 # Traefik (HTTP -> redirect para HTTPS)
          443 # Traefik (TLS, incluindo o ACME do Let's Encrypt)
        ];

        # Traefik e DNS são geridos pelo compose, não pelo Nix, por isso
        # abrem as suas próprias portas no socket do docker.
        trustedInterfaces = [
          "wt0"
        ];

        # Só na malha: painéis e portas directas que os composes publicam em
        # localhost ou que não têm proxy no Traefik.
        interfaces.wt0.allowedTCPPorts = [
          22 # SSH
          83 # Technitium DoH / HTTP
          222 # Forgejo (git@)
          444 # Technitium DoH
          3000 # Forgejo (acesso directo)
          3002 # MinePanel frontend
          3008 # Wiki.js
          5380 # console do Technitium
          8080 # Vaultwarden (o compose publica 8080:80)
          8123 # Home Assistant
          8443 # code-server
          8086 # Nextcloud AIO
        ];

        # DNS e DoH do Technitium: o container publica-os no host, por isso
        # vêm aqui em vez de irem para allowedUDPPorts global.
        interfaces.wt0.allowedUDPPorts = [
          53
          444
          5300
        ];

        allowPing = false;
      };
    };
  };
}
