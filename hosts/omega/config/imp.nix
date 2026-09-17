{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  imports = [
    ../../../modules/common # base compartilhada (ssh, sudo, docker, netbird)
    ./pkgs.nix # pacotes extras do servidor
    ./nix-helper.nix # ajustes do auxiliar nh (hoje vazio)
    ./self-host/self-host.nix # sysctl + docker IPv6
    ./self-host/firewall.nix # portas publicas vs rede NetBird
  ];
}
