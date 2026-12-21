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
      vaultMirrorSecrets = [
        "vault_mirror/source_client_id"
        "vault_mirror/source_client_secret"
        "vault_mirror/source_password"
        "vault_mirror/dest_client_id"
        "vault_mirror/dest_client_secret"
        "vault_mirror/dest_password"
        "vault_mirror/backup_passphrase"
      ];
    in
    lib.mkMerge [
      {
        sops = {
          secrets = {
            "vaultwarden/admin_token" = { };
          }
          // lib.genAttrs vaultMirrorSecrets (_: { });

          templates = {
            "vaultwarden.env" = {
              content = ''
                ADMIN_TOKEN=${config.sops.placeholder."vaultwarden/admin_token"}
              '';
              owner = "vaultwarden";
              group = "vaultwarden";
            };

            "vault-mirror.env".content = ''
              SOURCE_CLIENT_ID=${config.sops.placeholder."vault_mirror/source_client_id"}
              SOURCE_CLIENT_SECRET=${config.sops.placeholder."vault_mirror/source_client_secret"}
              SOURCE_PASSWORD=${config.sops.placeholder."vault_mirror/source_password"}
              DEST_CLIENT_ID=${config.sops.placeholder."vault_mirror/dest_client_id"}
              DEST_CLIENT_SECRET=${config.sops.placeholder."vault_mirror/dest_client_secret"}
              DEST_PASSWORD=${config.sops.placeholder."vault_mirror/dest_password"}
              BACKUP_PASSPHRASE=${config.sops.placeholder."vault_mirror/backup_passphrase"}
            '';
          };
        };

        services.vaultwarden = {
          enable = true;
          backupDir = "/var/backup/vaultwarden";
          config = {
            DOMAIN = "https://vault.${inventory.domain}";
            SIGNUPS_ALLOWED = false;
            ROCKET_ADDRESS = "127.0.0.1";
            ROCKET_PORT = 8080;
            IP_HEADER = "X-Real-IP";
          };
          environmentFile = config.sops.templates."vaultwarden.env".path;
        };

        systemd = {
          tmpfiles.rules = [
            "d /var/lib/vault-mirror 0700 root root -"
            "d /var/lib/vault-mirror/backups 0700 root root -"
          ];

          # Executa o backup nativo do SQLite a cada 6 horas (0 */6 * * *)
          timers.backup-vaultwarden.timerConfig = {
            OnCalendar = "*-*-* 00,06,12,18:00:00";
          };

          # Garante ajuste prévio do systemd-tmpfiles em ativações e encadeia upload para a nuvem
          services.backup-vaultwarden = {
            after = [
              "systemd-tmpfiles-setup.service"
              "systemd-tmpfiles-resetup.service"
            ];
            unitConfig = {
              OnSuccess = "vaultwarden-dropbox-backup.service";
              OnFailure = "backup-failure-notify@%n.service";
            };
          };
        };

        # `pull = "missing"` evita puxar imagem no boot; o timer do Podman
        # atualiza a tag `latest` às 04:00 via `AutoUpdate=registry`.
        virtualisation.quadlet.containers.vault-mirror = {
          autoStart = true;
          unitConfig.OnFailure = "backup-failure-notify@%n.service";
          containerConfig = {
            image = "ghcr.io/nikitamgrimm/vault-mirror:latest";
            pull = "missing";
            autoUpdate = "registry";
            dropCapabilities = [ "ALL" ];
            noNewPrivileges = true;
            exec = [ "daemon" ];
            environments = {
              SOURCE_SERVER = "https://vault.${inventory.domain}";
              DEST_SERVER = "https://vault.canine.tools";
              SCHEDULE = "0 3 * * *";
              RUST_LOG = "info";
              TZ = "America/Bahia";
            };
            environmentFiles = [
              config.sops.templates."vault-mirror.env".path
            ];
            volumes = [
              "/var/lib/vault-mirror/backups:/app/backups"
              "/etc/localtime:/etc/localtime:ro"
            ];
          };
        };
      }
      {
        services.cloudBackup.jobs.vaultwarden-dropbox-backup = {
          templateName = "vaultwarden-backup.env";
          user = "vaultwarden";
          remoteDir = "vaultwarden";
          prepareScript = ''
            BACKUP_DIR="/var/backup/vaultwarden"
            ARCHIVE_DIR="$BACKUP_DIR/archives"
            mkdir -p "$ARCHIVE_DIR"

            TIMESTAMP=$(${pkgs.coreutils}/bin/date +"%Y-%m-%dT%H-%M-%S")
            ARCHIVE_PATH="$ARCHIVE_DIR/vaultwarden-backup-$TIMESTAMP.tar.gz"

            # Empacota o backup local excluindo os arquivos já arquivados e dados transitórios
            ${pkgs.gnutar}/bin/tar -czf "$ARCHIVE_PATH" \
              --exclude='archives' \
              --exclude='sends' \
              -C "$BACKUP_DIR" .
          '';
          sourcePathExpr = ''"$ARCHIVE_PATH"'';
          localPruneScript = ''
            ${pkgs.findutils}/bin/find "$ARCHIVE_DIR" -name "vaultwarden-backup-*.tar.gz" -mtime +30 -delete
          '';
        };
      }
    ];
}
