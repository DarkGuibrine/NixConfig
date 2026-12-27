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
        package = pkgs.appimage-run.override {
          extraPkgs = p: [
            p.libsoup_3
            p.webkitgtk_4_1
          ];
        };
      };

      environment.systemPackages = with pkgs; [
        docker-compose
      ];

      virtualisation.docker.storageDriver = "overlay2";
      systemd.services.docker = {
        bindsTo = [ "zfs-mount.service" ];
        after = [ "zfs-mount.service" ];
      };
    };
}
