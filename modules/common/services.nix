# Serviços base: VPN NetBird, firewall nftables e Docker com auto-limpeza.
# nftables é o backend moderno do firewall (substitui iptables).
{ ... }:
{
  services.netbird = {
    enable = true;
    ui.enable = true;
  };
  networking.nftables.enable = true;
  networking.firewall.enable = true;
  virtualisation.docker = {
    enable = true;
    autoPrune.enable = true;
  };
}
