{ ... }:
let
  common = {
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
  };
in
{
  hosts.Alfa.nixos = common;
  hosts.omega.nixos = common;
}
