{
  hosts.omega.nixos.networking.firewall = {
    allowedTCPPorts = [
      22
      80 # Traefik (HTTP -> redirect para HTTPS)
      443 # Traefik (TLS, incluindo o ACME do Let's Encrypt)
      222 # Forgejo (git@ SSH)
    ];

    allowedUDPPorts = [
      3478 # NetBird STUN/TURN (NAT traversal P2P publicado pelo container netbird-server)
    ];

    interfaces.wt0 = {
      allowedTCPPorts = [
        53 # Technitium DNS (TCP para respostas grandes/DNSSEC)
        83 # Technitium DoH / HTTP
        222 # Forgejo (git@)
        444 # Technitium DoH
        5380 # console do Technitium
      ];

      # DNS e DoH do Technitium: o container publica-os no host, por isso
      # vêm aqui em vez de irem para allowedUDPPorts global.
      allowedUDPPorts = [
        53
        444
        5300
      ];
    };

    # Bloqueia pacotes da internet pública que sofreram DNAT pelo Podman (netavark)
    # em direção ao container Technitium DNS (172.30.0.53), permitindo apenas tráfego
    # vindo da malha NetBird (wt0) ou da própria bridge de containers.
    # Também limpa o fwmark aplicado pelo Exit Node do NetBird ao encaminhar pacotes
    # de wt0 para 172.30.0.53, evitando masquerade para 172.30.0.1 e preservando o IP
    # real (100.104.x.x) de cada peer nos logs e estatísticas do Technitium.
    extraForwardRules = ''
      iifname != { "wt0", "podman*", "netbird*" } ip daddr 172.30.0.53 tcp dport { 53, 83, 444, 5380 } drop
      iifname != { "wt0", "podman*", "netbird*" } ip daddr 172.30.0.53 udp dport { 53, 444, 5300 } drop
      iifname "wt0" ip daddr 172.30.0.53 meta mark set 0
    '';

    allowPing = false;
  };
}
