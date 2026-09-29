# Firewall do omega (nftables).
#
# Postura: a única coisa aberta para a internet é 80/443 (nginx) e 51820/udp
# (túnel WireGuard dos peers NetBird até o exit node). Todo o resto — Forgejo,
# MinePanel, Wiki.js, console do Technitium, gluetun — responde apenas pela
# interface wt0, que é a malha NetBird.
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
    # ATENÇÃO: garanta acesso via NetBird antes do rebuild — SSH público foi fechado.
    networking = {
      nftables.enable = true;

      firewall = {
        enable = true;

        # TEMPORARIO: durante a migracao o stack novo precisa derrubar o
        # gluetun (exit node da malha). Se voce entra por ele, `./parar-stack-
        # antigo.sh parar` te desconecta e nao ha como reverter sem outro
        # caminho. O 22 publico e a rede de seguranca enquanto isso dura.
        # Volte para [ 80 443 ] depois que tudo estiver de pe.
        allowedTCPPorts = [
          22
          80
          443
        ];

        # 51820/udp é o túnel WireGuard dos peers até o exit node.
        allowedUDPPorts = [
          51820
        ];

        trustedInterfaces = [
          "wt0"
        ];

        interfaces.wt0.allowedTCPPorts = [
          22 # SSH
          53 # Technitium DNS
          83 # Technitium DoH
          222 # Forgejo (git@)
          444 # Technitium DoH
          3000 # Forgejo (acesso direto, sem passar pelo nginx)
          3002 # MinePanel
          5380 # console do Technitium
          8000 # Gluetun control server
          8001 # Gluetun webui
          8123 # Home Assistant
          8388 # Gluetun shadowsocks
          8443 # code-server
          8888 # Gluetun HTTP proxy
          9000 # NetBird
        ];

        # DNS e DoH do Technitium só na malha, como antes do porte.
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
