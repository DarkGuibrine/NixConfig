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
  networking = {
    bridges.vmbr0.interfaces = [ "enp9s0" ];
    interfaces.vmbr0.useDHCP = lib.mkDefault true;
  };

  nixpkgs.overlays = [
    inputs.proxmox-nixos.overlays."x86_64-linux"
  ];

}
