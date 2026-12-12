{ inputs, ... }:
{
  flake.modules.nixos.omega = {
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

      quadlet = {
        enable = true;
        autoUpdate = {
          enable = true;
          calendar = "04:00";
        };
        networks.netbird.networkConfig = {
          driver = "bridge";
          ipv6 = true;
          subnets = [
            "172.30.0.0/24"
            "fd00:172:30::/64"
          ];
          gateways = [
            "172.30.0.1"
            "fd00:172:30::1"
          ];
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
