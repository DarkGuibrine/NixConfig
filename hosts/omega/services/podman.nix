{
  hosts.omega.nixos = {
    virtualisation = {
      podman = {
        enable = true;
        dockerCompat = true;
        dockerSocket.enable = true;
        autoPrune = {
          enable = true;
          dates = "weekly";
        };
        defaultNetwork.settings.dns_enabled = false;
      };

      oci-containers.backend = "podman";
    };

    # Atualiza automaticamente de madrugada containers marcados com `--label=io.containers.autoupdate=registry`
    systemd = {
      services.podman-auto-update.unitConfig.OnFailure = "backup-failure-notify@%n.service";

      timers.podman-auto-update = {
        wantedBy = [ "timers.target" ];
        timerConfig = {
          OnCalendar = "04:00";
          Persistent = true;
        };
      };
    };

    system.activationScripts.podmanDockerCompat = ''
      if [ -e /run/docker.sock ] && [ ! -L /run/docker.sock ]; then
        rm -f /run/docker.sock
        ln -sf /run/podman/podman.sock /run/docker.sock
      fi
    '';
  };
}
