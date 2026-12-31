{ config, ... }:
let
  inherit (config) inventory;
in
{
  flake.modules.nixos.omega =
    _:
    let
      omegaNetbirdIp = inventory.netbirdIps.omega;
    in
    {
      networking = {
        firewall = {
          allowedTCPPorts = [
            22
            80 # Traefik (HTTP -> redirect para HTTPS)
            443 # Traefik (TLS, incluindo o ACME do Let's Encrypt)
            222 # Forgejo (git@ SSH)
          ];

          allowedUDPPorts = [
            3478 # NetBird STUN/TURN (NAT traversal P2P publicado pelo container netbird-server)
            51830 # WireGuard do netbird-proxy (conexão P2P do proxy reverso)
          ];

          interfaces.wt0 = {
            allowedTCPPorts = [
              53 # Technitium DNS (TCP para respostas grandes/DNSSEC)
            ];

            allowedUDPPorts = [
              53 # Technitium DNS (UDP)
            ];
          };

          allowPing = true;
        };

        # Isola o container Technitium DNS (172.30.0.53) contra pacotes vindos da internet pública
        # antes do DNAT/forward do Netavark (Podman), permitindo apenas wt0, loopback e bridges internas.
        # Também limpa o fwmark do NetBird depois do `netbird-mangle-prerouting` (prioridade
        # mangle) e antes do DNAT do Netavark: o mark 0x1bd2x contém o bit 0x2000 que o
        # POSTROUTING do Netavark usa para masquerade, senão todo peer vira 172.30.0.1.
        nftables.tables.omega-dns-isolation = {
          family = "inet";
          content = ''
            chain prerouting-mangle {
              type filter hook prerouting priority mangle + 10; policy accept;
              iifname "wt0" ip daddr { ${omegaNetbirdIp}, 172.30.0.53 } meta mark set 0
            }

            chain prerouting-filter {
              type filter hook prerouting priority dstnat - 10; policy accept;
              iifname != { "lo", "wt0", "podman*", "netbird*" } tcp dport 53 drop
              iifname != { "lo", "wt0", "podman*", "netbird*" } udp dport 53 drop
            }

            chain forward-filter {
              type filter hook forward priority filter - 10; policy accept;
              ct state established,related accept
              # STUN/TURN público do netbird-server (DNAT do Netavark para 172.30.0.2:3478)
              ip daddr 172.30.0.2 udp dport 3478 accept
              # WireGuard P2P publicado pelo netbird-proxy
              ip daddr 172.30.0.5 udp dport 51830 accept
              iifname != { "lo", "wt0", "podman*", "netbird*" } ip daddr 172.30.0.0/24 drop
              iifname != { "lo", "wt0", "podman*", "netbird*" } ip6 daddr fd00:172:30::/64 drop
            }
          '';
        };
      };
    };
}
