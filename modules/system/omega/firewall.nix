{
  lib,
  ...
}:

{
  config.hosts.omega.nixos = {
    networking = {
      nftables.enable = true;

      firewall = {
        enable = true;
        allowedTCPPorts = [
          22
          80 # Traefik (HTTP -> redirect para HTTPS)
          443 # Traefik (TLS, incluindo o ACME do Let's Encrypt)
        ];

        trustedInterfaces = [
          "wt0"
        ];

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
