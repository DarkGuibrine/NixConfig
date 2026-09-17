{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:

{

  # Base (netbird, openssh hardened com PermitRootLogin="no",
  # fail2ban, docker.enable+autoPrune) em modules/common. Aqui só deltas.
  boot.kernel.sysctl = {
    # libera roteamento: necessario p/ docker/traefik e VPN encaminharem
    "net.ipv4.ip_forward" = true;
    "net.ipv4.conf.all.forwarding" = true;
    "net.ipv6.conf.all.forwarding" = true;
    "net.ipv6.conf.default.forwarding" = true; # cobre interfaces futuras do docker/vpn
  };

  users.groups.docker = { };
  virtualisation.docker = {
    daemon.settings = {
      ipv6 = true; # habilita IPv6 nos containers
      fixed-cidr-v6 = "fd00:db8:1::/64"; # faixa local (ULA doc) p/ rede docker
      ip6tables = true; # docker gerencia regras ip6tables sozinho
    };
  };

}
