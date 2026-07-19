{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{
  imports = [
    inputs.proxmox-nixos.nixosModules.proxmox-ve
  ];

  services = {
    proxmox-ve = {
      enable = true;
      ipAddress = "192.168.0.1";
      bridges = [ "vmbr0" ];
    };
  };
  systemd = {
      network = {
        enable = true;
        wait-online.enable = false;
        netdevs = {
          "10-vmbr0" = {
            netdevConfig = {
              Name = "vmbr0";
              Kind = "bridge";
            };
            bridgeConfig = {
              MulticastSnooping = false;
            };
          };
        };
        networks = {
          "10-lan" = {
            matchConfig.Name = "enp3s0";
            linkConfig.RequiredForOnline = "enslaved";
            networkConfig.Bridge = "vmbr0";
          };
          "10-lan-bridge" = {
            matchConfig.Name = "vmbr0";
            linkConfig.RequiredForOnline = "routable";
            networkConfig = {
              IPv6AcceptRA = true;
              DHCP = "ipv4";
            };
          };
        };
      };
    };

  nixpkgs.overlays = [
    inputs.proxmox-nixos.overlays."x86_64-linux"
  ];

}
