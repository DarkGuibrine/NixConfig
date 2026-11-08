{
  hosts.omega.nixos =
    {
      config,
      inventory,
      pkgs,
      ...
    }:
    {
      sops = {
        secrets = {
          "vaultwarden/admin_token" = { };
          "vaultwarden/dropbox_refresh_token" = { };
          "vaultwarden/dropbox_app_key" = { };
          "vaultwarden/dropbox_app_secret" = { };
        };

        templates = {
          "vaultwarden.env" = {
            content = ''
              ADMIN_TOKEN=${config.sops.placeholder."vaultwarden/admin_token"}
            '';
            owner = "vaultwarden";
            group = "vaultwarden";
          };

          "vaultwarden-backup.env" = {
            content = ''
              RCLONE_CONFIG_DROPBOX_TYPE=dropbox
              RCLONE_CONFIG_DROPBOX_CLIENT_ID=${config.sops.placeholder."vaultwarden/dropbox_app_key"}
              RCLONE_CONFIG_DROPBOX_CLIENT_SECRET=${config.sops.placeholder."vaultwarden/dropbox_app_secret"}
              RCLONE_CONFIG_DROPBOX_TOKEN='{"access_token":"","token_type":"bearer","refresh_token":"${
                config.sops.placeholder."vaultwarden/dropbox_refresh_token"
              }","expiry":"0001-01-01T00:00:00Z"}'
            '';
            owner = "vaultwarden";
            group = "vaultwarden";
          };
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
        # Executa o backup nativo do SQLite a cada 6 horas (paridade com o docker-compose original: 0 */6 * * *)
        timers.backup-vaultwarden.timerConfig = {
          OnCalendar = "*-*-* 00,06,12,18:00:00";
        };

        # Ao concluir o dump SQLite local com sucesso, dispara o empacotamento e sincronização com o Dropbox
        services.backup-vaultwarden.unitConfig = {
          OnSuccess = "vaultwarden-dropbox-backup.service";
          OnFailure = "backup-failure-notify@%n.service";
        };

        services.vaultwarden-dropbox-backup = {
          description = "Upload vaultwarden backup to Dropbox";
          unitConfig.OnFailure = "backup-failure-notify@%n.service";
          path = with pkgs; [
            gnutar
            gzip
            coreutils
            findutils
            rclone
          ];
          serviceConfig = {
            Type = "oneshot";
            User = "vaultwarden";
            Group = "vaultwarden";
            EnvironmentFile = config.sops.templates."vaultwarden-backup.env".path;
            ExecStart = "${pkgs.writeShellScript "vaultwarden-dropbox-backup" ''
              set -euo pipefail

              BACKUP_DIR="/var/backup/vaultwarden"
              ARCHIVE_DIR="$BACKUP_DIR/archives"
              mkdir -p "$ARCHIVE_DIR"

              TIMESTAMP=$(${pkgs.coreutils}/bin/date +"%Y-%m-%dT%H-%M-%S")
              ARCHIVE_NAME="vaultwarden-backup-$TIMESTAMP.tar.gz"
              ARCHIVE_PATH="$ARCHIVE_DIR/$ARCHIVE_NAME"

              # Empacota o backup local excluindo os arquivos já arquivados e dados transitórios
              ${pkgs.gnutar}/bin/tar -czf "$ARCHIVE_PATH" \
                --exclude='archives' \
                --exclude='sends' \
                -C "$BACKUP_DIR" .

              # Envia a cópia empacotada para o Dropbox via rclone
              ${pkgs.rclone}/bin/rclone copy "$ARCHIVE_PATH" dropbox:/backups/vaultwarden/

              # Remove arquivos locais com mais de 30 dias de retenção
              ${pkgs.findutils}/bin/find "$ARCHIVE_DIR" -name "vaultwarden-backup-*.tar.gz" -mtime +30 -delete

              # Pruna arquivos remotos no Dropbox com mais de 30 dias de retenção
              ${pkgs.rclone}/bin/rclone delete --min-age 30d dropbox:/backups/vaultwarden/
            ''}";
          };
        };
      };

      virtualisation.oci-containers.containers.vault-mirror = {
        image = "ghcr.io/nikitamgrimm/vault-mirror:latest";
        pull = "newer";
        autoStart = true;
        extraOptions = [
          "--label=io.containers.autoupdate=registry"
        ];
        cmd = [ "daemon" ];
        environmentFiles = [
          "/var/lib/vault-mirror/vault-mirror.env"
        ];
        volumes = [
          "/var/lib/vault-mirror/backups:/app/backups"
          "/etc/localtime:/etc/localtime:ro"
        ];
      };
    };
}
