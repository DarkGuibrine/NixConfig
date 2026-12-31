{ config, ... }:
let
  inherit (config) inventory;
in
{
  flake.modules.nixos.omega =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (inventory) domain;
    in
    lib.mkMerge [
      {
        sops.secrets = {
          "forgejo/runner_token" = { };
          "forgejo/internal_token" = {
            owner = "forgejo";
            group = "forgejo";
          };
          "forgejo/jwt_secret" = {
            owner = "forgejo";
            group = "forgejo";
          };
          "forgejo/lfs_jwt_secret" = {
            owner = "forgejo";
            group = "forgejo";
          };
        };

        services.forgejo = {
          enable = true;
          package = pkgs.forgejo;
          database = {
            type = "mysql";
            createDatabase = true;
            user = "forgejo";
            name = "forgejo";
            socket = "/run/mysqld/mysqld.sock";
          };
          secrets = {
            security.INTERNAL_TOKEN = lib.mkForce config.sops.secrets."forgejo/internal_token".path;
            oauth2.JWT_SECRET = lib.mkForce config.sops.secrets."forgejo/jwt_secret".path;
            server.LFS_JWT_SECRET = lib.mkForce config.sops.secrets."forgejo/lfs_jwt_secret".path;
          };
          settings = {
            DEFAULT = {
              APP_NAME = "DarkGui: Git";
              APP_SLOGAN = "meu repositorio do git";
            };
            server = {
              DOMAIN = "git.${domain}";
              SSH_DOMAIN = "git.${domain}";
              ROOT_URL = "https://git.${domain}/";
              HTTP_ADDR = "127.0.0.1";
              HTTP_PORT = 3000;
              START_SSH_SERVER = true;
              SSH_PORT = 222;
              SSH_LISTEN_PORT = 222;
              SSH_USER = "git";
              BUILTIN_SSH_SERVER_USER = "git";
              SSH_SERVER_HOST_KEYS = "data/ssh/ssh_host_ed25519_key, data/ssh/ssh_host_rsa_key, data/ssh/ssh_host_ecdsa_key";
              OFFLINE_MODE = true;
              LFS_START_SERVER = true;
            };
            security = {
              INSTALL_LOCK = true;
              REVERSE_PROXY_LIMIT = 1;
              REVERSE_PROXY_TRUSTED_PROXIES = "127.0.0.0/8,::1";
              PASSWORD_HASH_ALGO = "pbkdf2_hi";
            };
            service = {
              DISABLE_REGISTRATION = true;
              REQUIRE_SIGNIN_VIEW = false;
              REGISTER_EMAIL_CONFIRM = false;
              ENABLE_NOTIFY_MAIL = false;
              ALLOW_ONLY_EXTERNAL_REGISTRATION = false;
              ENABLE_CAPTCHA = false;
              DEFAULT_KEEP_EMAIL_PRIVATE = false;
              DEFAULT_ALLOW_CREATE_ORGANIZATION = true;
              DEFAULT_ENABLE_TIMETRACKING = true;
              NO_REPLY_ADDRESS = "noreply.localhost";
            };
            openid = {
              ENABLE_OPENID_SIGNIN = true;
              ENABLE_OPENID_SIGNUP = false;
            };
            repository = {
              ROOT = "/var/lib/forgejo/repositories";
            };
            actions = {
              ENABLED = true;
              DEFAULT_ACTIONS_URL = "self";
            };
            metrics.ENABLED = true;
          };
          lfs.enable = true;
        };

        systemd.tmpfiles.rules = [
          "d '/var/backup/forgejo' 0750 forgejo forgejo 30d -"
          "z '/var/backup/forgejo' 0750 forgejo forgejo - -"
        ];

        services.forgejo-runner = {
          instances.omega = {
            enable = true;
            secrets = {
              server.connections.default.token_url = config.sops.secrets."forgejo/runner_token".path;
            };
            settings = {
              runner.labels = [
                "nixos:host"
              ];
              server.connections.default = {
                # Conecta direto no loopback local do Forgejo para evitar problemas de hairpin NAT / DNS / TLS
                url = "http://127.0.0.1:3000";
                uuid = "efb8e2b3-a6c2-45c2-9faf-eff4137f4ebb";
              };
            };
          };
        };

        systemd = {
          services = {
            forgejo = {
              unitConfig.OnFailure = "backup-failure-notify@%n.service";
              serviceConfig = {
                CapabilityBoundingSet = lib.mkForce [ "CAP_NET_BIND_SERVICE" ];
                AmbientCapabilities = lib.mkForce [ "CAP_NET_BIND_SERVICE" ];
                PrivateUsers = lib.mkForce false;
              };
            };

            # Expõe as ferramentas Nix no PATH para jobs `runs-on: nixos` (`nixos:host`)
            # sem conceder acesso ao socket rootful do Podman (evita escape para root).
            forgejo-runner-omega = {
              after = [ "forgejo.service" ];
              wants = [ "forgejo.service" ];
              path = with pkgs; [
                bash
                config.nix.package
                coreutils
                curl
                deadnix
                dix
                findutils
                gawk
                git
                gnugrep
                gnused
                gnutar
                gzip
                jq
                lixPackageSets.git.nix-eval-jobs
                nixfmt
                nodejs
                statix
              ];
              serviceConfig = {
                ProtectSystem = "strict";
                ProtectHome = true;
                PrivateTmp = true;
                NoNewPrivileges = true;
                ReadWritePaths = [
                  "/nix/var/nix/daemon-socket"
                ];
                InaccessiblePaths = [
                  "/etc/ssh"
                  "/run/secrets"
                  "/run/secrets.d"
                  "-/var/backup"
                  "-/var/lib/vaultwarden"
                  "-/var/lib/rclone"
                ];
              };
            };

            # Ao concluir o dump local do Forgejo (04:31), envia para o Proton Drive
            forgejo-dump = {
              description = "Forgejo dump";
              after = [
                "forgejo.service"
                "systemd-tmpfiles-setup.service"
                "systemd-tmpfiles-resetup.service"
              ];
              path = [ pkgs.forgejo ];
              environment = {
                USER = "forgejo";
                HOME = "/var/lib/forgejo";
                FORGEJO_WORK_DIR = "/var/lib/forgejo";
                FORGEJO_CUSTOM = "/var/lib/forgejo/custom";
              };
              serviceConfig = {
                Type = "oneshot";
                User = "forgejo";
                ExecStart = "${lib.getExe config.services.forgejo.package} dump --type zip";
                WorkingDirectory = "/var/backup/forgejo";
              };
              unitConfig = {
                OnSuccess = "forgejo-cloud-backup.service";
                OnFailure = "backup-failure-notify@%n.service";
              };
            };
          };
          timers.forgejo-dump = {
            description = "Forgejo dump timer";
            partOf = [ "forgejo-dump.service" ];
            wantedBy = [ "timers.target" ];
            timerConfig = {
              OnCalendar = "04:31";
              Persistent = true;
            };
          };
        };
      }
      {
        services.cloudBackup.jobs.forgejo-cloud-backup = {
          user = "root";
          remoteDir = "forgejo";
          enableDropbox = false;
          protonRetention = "14d";
          prepareScript = ''
            LATEST_DUMP=$(${pkgs.findutils}/bin/find /var/backup/forgejo -maxdepth 1 -type f -name "forgejo-dump-*.zip" -printf '%T@ %p\n' | ${pkgs.coreutils}/bin/sort -nr | ${pkgs.coreutils}/bin/head -n 1 | ${pkgs.coreutils}/bin/cut -d' ' -f2-)
            if [ -z "$LATEST_DUMP" ]; then
              echo "Erro: nenhum dump do Forgejo encontrado em /var/backup/forgejo" >&2
              exit 1
            fi
          '';
          sourcePathExpr = ''"$LATEST_DUMP"'';
          localPruneScript = ''
            ${pkgs.findutils}/bin/find /var/backup/forgejo -maxdepth 1 -type f -name "forgejo-dump-*.zip" -mtime +30 -delete
          '';
        };
      }
    ];
}
