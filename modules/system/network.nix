{ lib, ... }:
{
  # Rede core e malha NetBird presentes em todas as máquinas.
  flake.modules.nixos.network = {
    services.netbird.clients.default = {
      port = 51820;
      name = "netbird";
      interface = "wt0";
      hardened = true;
      dir.state = lib.mkDefault "/var/lib/netbird";
      environment = {
        NB_ENABLE_PQ_MLKEM = "true";
        NB_PQ_MLKEM_STRICT = "false";
      };
    };

    # systemd-resolved evita corrida entre NetworkManager e openresolv no /etc/resolv.conf
    # e habilita Split-DNS / Match Domains nativos do NetBird via D-Bus.
    services.resolved.enable = true;

    networking = {
      networkmanager.dns = "systemd-resolved";
      nftables.enable = true;
      firewall.enable = true;
    };
  };
}
