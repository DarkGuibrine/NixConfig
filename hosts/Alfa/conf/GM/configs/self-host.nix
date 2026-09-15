{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  services.netbird = {
    enable = true;
    ui.enable = true;
  };

  networking.nftables.enable = true;
  networking.firewall = {
    enable = true;
    trustedInterfaces = [ "wt0" ];
  };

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
    enable = true;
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

  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      MaxAuthTries = 3;
    };
  };

  services.fail2ban.enable = true;

  services.sunshine = {
    enable = true;
    autoStart = true;
    capSysAdmin = true;
    openFirewall = true;

  };

}
