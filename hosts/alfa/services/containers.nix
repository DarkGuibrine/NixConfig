{
  hosts.Alfa.nixos =
    {
      inputs,
      pkgs,
      ...
    }:
    {
      nix.registry.home-manager.flake = inputs.home-manager;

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

      # OpenZFS 2.2+ suporta nativamente overlayfs (`overlay2`), evitando centenas de
      # clones/snapshots ZFS filhos gerados pelo storage driver legado `zfs`.
      virtualisation.docker.storageDriver = "overlay2";

      # `bindsTo` (e não `requires`) impede o Docker de escrever no diretório de
      # fallback do zpool caso o pool esteja desmontado.
      systemd.services.docker = {
        bindsTo = [ "zfs-mount.service" ];
        after = [ "zfs-mount.service" ];
      };
    };
}
