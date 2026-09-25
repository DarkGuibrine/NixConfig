{ ... }:
{
  flake-file.inputs.punktfunk.url = "git+https://git.unom.io/unom/punktfunk?ref=refs/tags/v0.39.0";

  hosts.Alfa.nixos =
    { inputs, ... }:
    {
      imports = [
        inputs.punktfunk.nixosModules.default
      ];

      networking.firewall.trustedInterfaces = [ "wt0" ];

      boot.kernel.sysctl = {
        "net.ipv6.conf.all.forwarding" = true;
      };

      users.users.gui.extraGroups = [
        "docker"
        "video"
        "render"
      ];

      virtualisation.docker = {
        storageDriver = "zfs";
        daemon.settings = {
          storage-opts = [ "zfs.fsname=zpool/docker" ];
        };
      };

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
        settings = {
          RUST_LOG = "info";
        };
      };

      services.sunshine = {
        enable = false;
        autoStart = false;
        capSysAdmin = false;
        openFirewall = false;
      };
    };
}
