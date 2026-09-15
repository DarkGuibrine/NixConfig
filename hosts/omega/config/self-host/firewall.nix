{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{
  networking.nftables.enable = true;
  # Portas públicas: só 22/80/443. Gerência (3000,9000,8443,etc) só via NetBird (100.104.0.0/16).
  networking.firewall = {
    enable = true;
    allowedTCPPorts = [
      22
      80
      443
    ];
    interfaces.wt0.allowedTCPPorts = [
      22
      3000
      8000
      8443
      9000
    ];
    trustedInterfaces = [
      "wt0" # netbird 100.104.0.0/16
      "docker0"
    ];
    allowedUDPPorts = [ ];
    interfaces.wt0.allowedUDPPorts = [
      53
      5300
    ];
    allowPing = false;
  };

  # Sem NAT 80->8000: o Traefik (Docker) escuta 80/443 direto e faz o roteamento.
  # O dashboard do Traefik deve escutar só no IP NetBird (ex.: --api.insecure=false + entrypoint em wt0)
  # ou ser acessado via `interfaces.wt0` abaixo, nunca exposto em 0.0.0.0.

}
