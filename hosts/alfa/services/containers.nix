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

      virtualisation.docker.storageDriver = "overlay2";
      systemd.services.docker = {
        bindsTo = [ "zfs-mount.service" ];
        after = [ "zfs-mount.service" ];
      };
    };
}
