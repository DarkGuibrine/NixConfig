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

  # NOTA: o `systemd.network.enable` anterior foi removido porque conflitava com
  # `networkmanager` (este host é desktop). Se precisar da bridge vmbr0 de verdade,
  # ativar aaa rede via systemd-networkd e desligar o NetworkManager.

  nixpkgs.overlays = [
    inputs.proxmox-nixos.overlays."x86_64-linux"
  ];

}
