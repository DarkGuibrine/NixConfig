{
  hosts.Alfa.nixos =
    {
      inputs,
      lib,
      pkgs,
      ...
    }:
    {
      nix = {
        settings = {
          extra-sandbox-paths = [ "/var/cache/ccache" ];
          # Preserva dependências de devShells ativos durante GC automático
          keep-outputs = true;
          keep-derivations = true;
        };
        registry.home-manager.flake = inputs.home-manager;
      };

      programs = {
        appimage = {
          enable = true;
          binfmt = true;
        };
        ccache = {
          enable = true;
          cacheDir = "/var/cache/ccache";
        };
      };

      security.wrappers.nix-ccache.source = lib.mkForce (lib.getExe pkgs.ccache);

      environment = {
        variables.CCACHE_DIR = "/var/cache/ccache";
        systemPackages = with pkgs; [
          docker-compose
          distrobox_git
          distroshelf
        ];
      };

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
