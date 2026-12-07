{
  flake.modules.nixos.alfa =
    {
      pkgs,
      ...
    }:
    {
      programs.appimage = {
        enable = true;
        binfmt = true;
      };

      environment.systemPackages = with pkgs; [
        docker-compose
        distrobox_git
        distroshelf
      ];

      services.flatpak.enable = true;
      virtualisation.docker.storageDriver = "overlay2";
      systemd.services.docker = {
        bindsTo = [ "zfs-mount.service" ];
        after = [ "zfs-mount.service" ];
      };
    };
}
