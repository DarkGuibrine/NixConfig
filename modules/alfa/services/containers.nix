{
  hosts.Alfa.nixos =
    {
      inputs,
      pkgs,
      ...
    }:
    {
      nix = {
        settings = {
          # Preserva dependências de devShells ativos durante GC automático
          keep-outputs = true;
          keep-derivations = true;
        };
        registry.home-manager.flake = inputs.home-manager;
      };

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

      virtualisation.docker = {
        storageDriver = "zfs";
        daemon.settings.storage-opts = [ "zfs.fsname=zpool/docker" ];
      };

      # `bindsTo` (e não `requires`) impede o Docker de escrever no diretório de
      # fallback do zpool caso o pool esteja desmontado.
      systemd.services.docker = {
        bindsTo = [ "zfs-mount.service" ];
        after = [ "zfs-mount.service" ];
      };
    };
}
