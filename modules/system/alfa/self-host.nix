{ ... }:
{
  flake-file.inputs.punktfunk.url = "git+https://git.unom.io/unom/punktfunk?ref=nix-stable";

  hosts.Alfa.nixos =
    {
      inputs,
      ...
    }:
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

      # `bindsTo` (e não `requires`) para o docker não escrever no diretório de
      # fallback do zpool enquanto o pool está fora.
      systemd.services.docker = {
        bindsTo = [ "zfs-mount.service" ];
        after = [ "zfs-mount.service" ];
      };

      services.punktfunk.host = {
        enable = false;
        users = [ "gui" ];
        autoStart = false;
        openFirewall = false;
        desktopSession = false;
        settings = {
          RUST_LOG = "info";
        };
      };

      systemd.user.services.punktfunk-scripting.environment.PUNKTFUNK_PLUGIN_SANDBOX = "off";

      systemd.user.tmpfiles.rules = [
        "d %h/.config/punktfunk/plugin-state 0700 %U %U -"
      ];

      services.sunshine = {
        enable = true;
        autoStart = true;
        capSysAdmin = true; # only needed for Wayland -- omit this when using with Xorg
        openFirewall = true;
      };
    };
}
