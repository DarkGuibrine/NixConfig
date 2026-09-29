# Technitium DNS Server nativo (substitui o container `dns-server` do compose
# do NetBird e o compose solto em self-host/technitium).
#
# O módulo do nixpkgs roda o binário direto, com StateDirectory em
# /var/lib/technitium-dns-server. A senha do console não é option: ela vive
# hasheada em `dns.config`, que é exatamente o arquivo que se migra do
# volume docker — então nada se perde na troca.
{
  lib,
  config,
  ...
}:

let
  inherit (lib) mkIf;
  cfg = config.selfHost;
in
{
  config.hosts.omega.nixos = mkIf cfg.enable.technitium {
    services.technitium-dns-server = {
      enable = true;
      # As portas ficam a cargo do firewall.nix, que só abre 53/83/444 na
      # interface wt0 (a malha NetBird). Abrir aqui deixaria DNS público.
      openFirewall = false;
    };

    systemd.tmpfiles.rules = [ "d /var/lib/technitium-dns-server 0755 root root - -" ];
  };
}
