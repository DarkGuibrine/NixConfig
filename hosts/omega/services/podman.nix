{ inputs, ... }:
{
  hosts.omega.nixos = {
    imports = [ inputs.quadlet-nix.nixosModules.quadlet ];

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

      # Gerencia containers e redes Podman como unidades nativas do systemd via Quadlet
      quadlet = {
        enable = true;
        autoUpdate = {
          enable = true;
          calendar = "04:00";
        };
        networks.netbird.networkConfig = {
          driver = "bridge";
          subnets = [ "172.30.0.0/24" ];
          gateways = [ "172.30.0.1" ];
          disableDns = true;
        };
      };
    };

    # Notifica via ntfy caso a atualização automática de madrugada falhe
    systemd = {
      services.podman-auto-update.unitConfig.OnFailure = "backup-failure-notify@%n.service";
      timers.podman-auto-update.timerConfig.Persistent = true;
    };

    system.activationScripts.podmanDockerCompat = ''
      if [ -e /run/docker.sock ] && [ ! -L /run/docker.sock ]; then
        rm -f /run/docker.sock
        ln -sf /run/podman/podman.sock /run/docker.sock
      fi
    '';
  };
}
