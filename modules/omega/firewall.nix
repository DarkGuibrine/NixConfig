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
        83 # Technitium DoH / HTTP
        222 # Forgejo (git@)
        444 # Technitium DoH
        3000 # Forgejo (acesso direto)
        3001 # Gatus (status page)
        3002 # MinePanel frontend
        3008 # Wiki.js
        5380 # console do Technitium
        8080 # Vaultwarden nativo (services.vaultwarden)
        8123 # Home Assistant
        8443 # code-server
        8086 # Nextcloud AIO
        8888 # SearXNG nativo (services.searx)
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
    extraForwardRules = ''
      iifname != { "wt0", "podman*", "netbird*" } ip daddr 172.30.0.53 tcp dport { 53, 83, 444, 5380 } drop
      iifname != { "wt0", "podman*", "netbird*" } ip daddr 172.30.0.53 udp dport { 53, 444, 5300 } drop
    '';

    allowPing = false;
  };
}
