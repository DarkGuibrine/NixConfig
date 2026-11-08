{
  # Serviços base presentes em absolutamente todas as máquinas
  common.nixos = {
    # NetBird - VPN Mesh (WireGuard-based)
    services.netbird.enable = true;

    # Firewall & Network
    networking = {
      nftables.enable = true;
      firewall.enable = true;
    };
  };
}
