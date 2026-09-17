{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  # Base (netbird, nftables, firewall.enable, docker.enable,
  # openssh hardened, fail2ban) em modules/common. Aqui só deltas do Alfa.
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

  # openssh/fail2ban vêm de modules/common (PermitRootLogin="no").

  services.sunshine = {
    enable = true;
    autoStart = true;
    capSysAdmin = true;
    openFirewall = true;

  };

}
