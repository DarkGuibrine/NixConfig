{ inputs, ... }:
{
  flake.modules.nixos.omega = {
    imports = [ inputs.quadlet-nix.nixosModules.quadlet ];

    virtualisation = {
      podman = {
        enable = true;
        dockerCompat = true;
        autoPrune = {
          enable = true;
          dates = "weekly";
        };
        defaultNetwork.settings.dns_enabled = false;
        dns.openFirewall = false;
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
  };
}
