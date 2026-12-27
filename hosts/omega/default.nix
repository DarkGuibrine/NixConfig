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
        tmp.cleanOnBoot = true;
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
        # DNS público confiável para o host não ficar sem resolução se o container
        # Technitium cair; o domínio interno é delegado via `resolved.dnsDelegates`.
        nameservers = [
          "9.9.9.9#dns.quad9.net"
          "1.1.1.1#cloudflare-dns.com"
        ];
        hosts.${config.inventory.netbirdIps.omega} = map (s: "${s.subdomain}.${config.inventory.domain}") (
          lib.filter (s: s.wt0Only or false) (
            import ./services/_catalog.nix { inherit (config.inventory) domain netbirdIps; }
          )
        );
      };

      # Users (mutableUsers mantido para senha local do sudo-rs)
      users = {
        mutableUsers = true;
        groups.rclone-backup = { };
        users.nixos = {
          isNormalUser = true;
          shell = pkgs.bash;
          extraGroups = [
            "networkmanager"
            "wheel"
            "podman"
            "netbird"
          ];
          openssh.authorizedKeys.keys = config.inventory.authorizedKeys.server;
        };
      };

      # deploy-rs copia closures via ssh-ng como `nixos`; ele já tem sudo NOPASSWD nesta VPS.
      nix = {
        daemonCPUSchedPolicy = "idle";
        daemonIOSchedClass = "idle";
        daemonIOSchedPriority = 7;
        settings.trusted-users = [
          "root"
          "nixos"
        ];
      };

      documentation.enable = false;

      xdg = {
        autostart.enable = false;
        icons.enable = false;
        menus.enable = false;
        mime.enable = false;
        sounds.enable = false;
      };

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
        enableEmergencyMode = false;

        settings.Manager = {
          RuntimeWatchdogSec = "15s";
          RebootWatchdogSec = "30s";
          KExecWatchdogSec = "1m";
        };

        # Permissões em /etc/nixos para permitir sync automático via Git (serviço nixos-git-sync como usuário nixos)
        tmpfiles.rules = [
          "d /etc/nixos 0775 nixos wheel -"
          "Z /etc/nixos - nixos wheel -"
          "d /home/nixos/.ssh 0700 nixos users -"
          "d /var/lib/rclone 2770 root rclone-backup -"
          "z /var/lib/rclone/rclone.conf 0660 root rclone-backup -"
          "z /var/lib/rclone/rclone.lock 0660 root rclone-backup -"
        ];
      };

      # Host key do Forgejo (porta 222) para o `nixos-git-sync` e o usuário `nixos`
      # não falharem na verificação em instalações limpas.
      programs.ssh.knownHosts."git-darkgui" = {
        hostNames = [ "[git.${config.inventory.domain}]:222" ];
        publicKey = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQCpwLTbujwRjWzqg7ridg0adK9P9DtqwrV64sveKqbdIIUQNJ9IyVlfpee8pFvzrt8oCDnTdoHCJ5EN//mKVOXMhqwr9x44TqYk9GTBxXzlIOwUMed0UvHLJOGECxJ9I28J3g6eCkMg5ySYohlr2rU5Fa8X7I0xsEjEnQ3gpehORDp0bMcuZHsP5gVQuWF3e/Zw3yyC27ISMUdPO+yX7kg3EDNKdP/u0q3+x1muOcpByachpIMaJCBZwu0ia3OKcocuIeP1U/NrV+OLXSHWRbYRTS2Dq4vtztw2ksZKTnh8UIqYodrQhBEQHYvXJMsHMxRPVtWIRMb8VCyVph4D7/iWhzLA5viSm/NtMbPrgFeX6+5xxeTp86HRcxfm0jVv9F5W/9kUM+lOU2P05Yru7HM+13JHYZqn+PNuqr5e17ZjdiLXyqqdep5V8HZuxKmhurweuvB6ftLhO4EjaokXbEuGO88+fjJyoxObLDiORR3Dh2NCaddcTcCQ59YEyjSwmpUnjzJ0M2lfFI1fSae/diGCfmuL2UfPNJg/sqemOaOSM3w2R1cdFwoPdOSSpSEHyj+u87VrO35M0euLvkDkhnEZlrYs2Ly9IbrH0hm7f7/HREfsL1dxkwYB70iAZ2SniKl5QTrYw3qccrKl3PIKZlK2NfNvFiMg0JLZbqBbloHeaw==";
      };

      services = {
        # O stub do resolved ocupa 127.0.0.53/54:53 e impede o Technitium de publicar :53.
        # `dnsDelegates` mantém split-horizon do domínio interno no Technitium sem
        # derrubar a resolução externa do host quando o container parar.
        resolved = {
          settings.Resolve = {
            DNSStubListener = "no";
            LLMNR = "false";
          };
          dnsDelegates.darkgui.Delegate = {
            DNS = [ "172.30.0.53" ];
            Domains = [ "~${config.inventory.domain}" ];
          };
        };

        # NetBird Routing Features (server habilita ip_forward e regras de roteamento para Exit Node/rotas)
        netbird.useRoutingFeatures = "server";

        getty.autologinUser = null;
      };

      environment.etc."resolv.conf".source = lib.mkForce "/run/systemd/resolve/resolv.conf";

      # O Chromium do Karakeep precisa de fontconfig/fontes.
      fonts = {
        fontconfig.enable = true;
        packages = [ pkgs.dejavu_fonts ];
      };

      monitoring.beszel = {
        hub = true;
        listen = "127.0.0.1:45876";
      };

      system.stateVersion = "25.11";
    };
}
