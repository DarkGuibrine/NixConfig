{ config, inputs, ... }:
{
  hosts.omega = {
    system = "aarch64-linux";
    homeUser = null;
    deploy = {
      hostname = config.inventory.netbirdIps.omega;
      sshUser = "nixos";
      remoteBuild = true;
      # `nixos` tem NOPASSWD no omega (ver `nixos.omega`), então o deploy-rs
      # não precisa injetar senha via stdin do sudo-rs.
      interactiveSudo = false;
    };

    modules = [
      "base"
      "nix"
      "caches"
      "security"
      "network"
      "git-sync"
      "shell"
      "alerts"
      "monitoring"
      "observability"
      "cloud-backup"
      "server"
    ];
  };

  flake.modules.nixos.omega =
    { lib, pkgs, ... }:
    {
      imports = [ inputs.disko.nixosModules.disko ];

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

      zramSwap = {
        enable = true;
        memoryPercent = 50;
        algorithm = "zstd";
      };

      networking = {
        hostName = "omega";
        networkmanager = {
          enable = true;
          settings.connection = {
            "ipv4.ignore-auto-dns" = true;
            "ipv6.ignore-auto-dns" = true;
          };
        };
        enableIPv6 = true;
        # Usa o Technitium local na bridge Podman para que serviços do próprio omega
        # não dependam de DNS externo ou da VPS Oracle.
        nameservers = [ "172.30.0.53" ];
        hosts.${config.inventory.netbirdIps.omega} = map (s: "${s.subdomain}.${config.inventory.domain}") (
          lib.filter (s: s.wt0Only or false) (
            import ./services/_catalog.nix { inherit (config.inventory) domain; }
          )
        );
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

      # deploy-rs copia closures via ssh-ng como `nixos`; o perfil server (srvos)
      # restringe trusted-users a root. `nixos` já tem sudo NOPASSWD nesta VPS.
      nix.settings.trusted-users = lib.mkOverride 49 [
        "root"
        "nixos"
      ];

      # deploy-rs ativa o perfil como `nixos` + `sudo`. Regra posterior à do wheel
      # (que exige senha), então vence: sudo sem senha para o usuário de deploy.
      # Consequência aceita: a chave SSH do `nixos` equivale a root nesta VPS.
      security.sudo-rs.extraRules = [
        {
          users = [ "nixos" ];
          commands = [
            {
              command = "ALL";
              options = [ "NOPASSWD" ];
            }
          ];
        }
      ];

      systemd = {
        # Permissões em /etc/nixos para permitir sync automático via Git (serviço nixos-git-sync como usuário nixos)
        tmpfiles.rules = [
          "d /etc/nixos 0775 nixos wheel -"
          "Z /etc/nixos - nixos wheel -"
          "d /var/lib/rclone 2770 root rclone-backup -"
          "z /var/lib/rclone/rclone.conf 0660 root rclone-backup -"
          "z /var/lib/rclone/rclone.lock 0660 root rclone-backup -"
        ];
      };

      services = {
        # Fallback seguro caso nenhum nameserver responda em bootstrap inicial.
        # O stub do resolved ocupa 127.0.0.53/54:53 e impede o Technitium de publicar :53.
        resolved.settings.Resolve = {
          FallbackDNS = [
            "9.9.9.9#dns.quad9.net"
            "1.1.1.1#cloudflare-dns.com"
          ];
          DNSStubListener = "no";
        };

        # NetBird Routing Features (server habilita ip_forward e regras de roteamento para Exit Node/rotas)
        netbird.useRoutingFeatures = "server";

        getty.autologinUser = null;
      };

      environment.etc."resolv.conf".source = lib.mkForce "/run/systemd/resolve/resolv.conf";

      # O Chromium do Karakeep precisa de fontconfig/fontes; o perfil server (srvos) desliga ambos.
      fonts = {
        fontconfig.enable = lib.mkOverride 49 true;
        packages = [ pkgs.dejavu_fonts ];
      };

      monitoring.beszel = {
        hub = true;
        listen = "127.0.0.1:45876";
      };

      system.stateVersion = "25.11";
    };
}
