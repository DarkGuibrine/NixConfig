{ ... }:
let
  common = {
    # NetBird - VPN Mesh (WireGuard-based)
    services.netbird = {
      enable = true;
      ui.enable = true;
    };

    # Firewall & Network
    networking.nftables.enable = true;
    networking.firewall.enable = true;

    # Docker
    virtualisation.docker = {
      enable = true;
      autoPrune.enable = true;
    };
  };
in
{
  hosts.Alfa.nixos = common;
  hosts.omega.nixos = common;
}
