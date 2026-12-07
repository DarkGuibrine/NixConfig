{
  # Rede core e malha NetBird presentes em todas as máquinas.
  flake.modules.nixos.network = {
    services.netbird.enable = true;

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
