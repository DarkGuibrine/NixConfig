{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  imports = [
    inputs.punktfunk.nixosModules.default
  ];

  networking.firewall.trustedInterfaces = [ "wt0" ];

  ## Configurações de Docker

  boot.kernel.sysctl = {
    "net.ipv6.conf.all.forwarding" = true;
  };

  users.users.gui.extraGroups = [
    "docker"
    "video"
    "render"
  ];
  users.groups.docker.gid = 131;

  virtualisation.docker = {
    storageDriver = "zfs";
    daemon.settings = {
      storage-opts = [ "zfs.fsname=zpool/docker" ];
    };
  };

  # Garante que o Docker só inicie DEPOIS que o ZFS montar os datasets
  systemd.services.docker = {
    after = [ "zfs-mount.service" ];
    bindsTo = [ "zfs-mount.service" ];
  };

  services.punktfunk.host = {
    enable = true;
    users = [ "gui" ];
    autoStart = true;
    openFirewall = true;
    desktopSession = true;
    settings = { RUST_LOG = "info"; }; # vira host.env
  };


  services.sunshine = {
    enable = false;
    autoStart = false;
    capSysAdmin = false;
    openFirewall = false;
  };

}
