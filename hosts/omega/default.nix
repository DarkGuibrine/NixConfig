{ config, inputs, ... }:
{
  hosts.omega = {
    system = "aarch64-linux";
    homeUser = null;
    deploy = {
      hostname = config.inventory.netbirdIps.omega;
      sshUser = "nixos";
      remoteBuild = true;
      interactiveSudo = true;
    };

    # Tudo que a VPS tem, na ordem de leitura.
    modules = [
      # base do sistema
      "base"
      "nix"
      "caches"
      "linuxtoys"
      "security"
      "network"
      "git-sync"
      "shell"
      # serviços desta máquina
      "harmonia"
      "monitoring"
    ];
  };

  # Conteúdo específico do omega (identidade, boot, usuários e serviços da VPS).
  nixos.omega = { pkgs, ... }: {
    imports = [ inputs.disko.nixosModules.disko ];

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
      # Usa o Technitium local na bridge Podman para que serviços do próprio omega
      # não dependam de DNS externo ou da VPS Oracle.
      nameservers = [ "172.30.0.53" ];
    };

    # Users (mutableUsers mantido para senha local do sudo-rs)
    users = {
      mutableUsers = true;
      groups.rclone-backup = { };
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

    systemd = {
      # Permissões em /etc/nixos para permitir sync automático via Git (serviço nixos-git-sync como usuário nixos)
      tmpfiles.rules = [
        "d /etc/nixos 0775 nixos wheel -"
        "Z /etc/nixos - nixos wheel -"
        "d /var/lib/rclone 2770 root rclone-backup -"
        "z /var/lib/rclone/rclone.conf 0660 root rclone-backup -"
        "z /var/lib/rclone/rclone.lock 0660 root rclone-backup -"
      ];

      # Template de alerta crítico quando qualquer rotina de backup/serviço falhar
      services."backup-failure-notify@" = {
        description = "Log critical alert and push notification on failure for %i";
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${pkgs.writeShellScript "backup-failure-notify" ''
            MSG="ALERTA CRÍTICO: Falha na rotina $1 em $(hostname)"
            ${pkgs.systemd}/bin/systemd-cat -t backup-alert -p crit echo "$MSG"
            ${pkgs.curl}/bin/curl -fsS -m 5 \
              -H "Title: Falha de Servico/Backup (omega)" \
              -H "Priority: urgent" \
              -H "Tags: rotating_light,skull" \
              -d "$MSG" \
              http://127.0.0.1:2586/infra-alerts >/dev/null 2>&1 || true
          ''} %i";
        };
      };
    };

    services = {
      # Fallback seguro caso nenhum nameserver responda em bootstrap inicial
      resolved.settings.Resolve.FallbackDNS = [
        "9.9.9.9#dns.quad9.net"
        "1.1.1.1#cloudflare-dns.com"
      ];

      # NetBird Routing Features (server habilita ip_forward e regras de roteamento para Exit Node/rotas)
      netbird.useRoutingFeatures = "server";

      getty.autologinUser = null;
    };

    # Hub de observabilidade + agente local (sem GPU nesta VPS).
    monitoring.beszel = {
      hub = true;
      listen = "127.0.0.1:45876";
    };

    system.stateVersion = "25.11";
  };
}
