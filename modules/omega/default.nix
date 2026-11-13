{ config, inputs, ... }:
{
  hosts.omega = {
    system = "aarch64-linux";
    homeUser = null;
    roles = [ ];
    deploy = {
      hostname = config.inventory.netbirdIps.omega;
      sshUser = "nixos";
      remoteBuild = true;
      interactiveSudo = true;
    };
    nixos =
      { pkgs, ... }:
      {
        # Imports - Hardware, Disco & Módulos externos
        imports = [
          ./_hardware-configuration.nix
          ./_disk-config.nix
          inputs.disko.nixosModules.disko
        ];

        # Boot & Initrd
        boot = {
          loader = {
            systemd-boot = {
              enable = true;
              configurationLimit = 10;
            };
            efi.canTouchEfiVariables = true;
          };
          tmp.useTmpfs = true;
        };

        # Nix Store Optimisation (só no omega: store em ext4; no Alfa é ZFS CoW)
        nix.optimise = {
          automatic = true;
          dates = [ "03:45" ];
        };

        # ZRAM Swap
        zramSwap = {
          enable = true;
          memoryPercent = 50;
          algorithm = "zstd";
        };

        # Networking
        networking = {
          hostName = "omega";
          networkmanager.enable = true;
          enableIPv6 = true;
        };

        # Users (mutableUsers mantido para senha local do sudo-rs)
        users = {
          mutableUsers = true;
          users.nixos = {
            isNormalUser = true;
            shell = pkgs.fish;
            extraGroups = [
              "networkmanager"
              "wheel"
              "podman"
            ];
            openssh.authorizedKeys.keys = config.inventory.authorizedKeys.server;
          };
        };

        # Permissões em /etc/nixos para permitir sync automático via Git (serviço nixos-git-sync como usuário nixos)
        systemd.tmpfiles.rules = [
          "d /etc/nixos 0775 nixos wheel -"
          "Z /etc/nixos - nixos wheel -"
        ];

        # Template de alerta crítico quando qualquer rotina de backup local/Dropbox falhar
        systemd.services."backup-failure-notify@" = {
          description = "Log critical alert on backup failure for %i";
          serviceConfig = {
            Type = "oneshot";
            ExecStart = "${pkgs.writeShellScript "backup-failure-notify" ''
              ${pkgs.systemd}/bin/systemd-cat -t backup-alert -p crit echo "ALERTA CRÍTICO: Falha na rotina de backup $1 em $(hostname)"
            ''} %i";
          };
        };

        # Getty & System Version
        services.getty.autologinUser = null;
        system.stateVersion = "25.11";
      };
  };
}
