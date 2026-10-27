{ ... }:
let
  common = {
    # NetBird - VPN Mesh (WireGuard-based)
    services.netbird.enable = true;

    # Firewall & Network
    networking.nftables.enable = true;
    networking.firewall.enable = true;

    # Docker
    virtualisation.docker = {
      enable = true;
      autoPrune.enable = true;
      daemon.settings = {
        log-driver = "json-file";
        log-opts = {
          "max-size" = "20m";
          "max-file" = "3";
        };
      };
    };
  };
in
{
  hosts.Alfa.nixos = {
    imports = [ common ];
    services.netbird.ui.enable = true;
  };
  hosts.omega.nixos = common;
}
