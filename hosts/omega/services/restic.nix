{
  hosts.omega.nixos =
    {
      config,
      pkgs,
      ...
    }:
    {
      # Garante permissões restritas (0700) nos diretórios de dumps SQL locais
      systemd = {
        tmpfiles.rules = [
          "d /var/backup 0700 root root -"
          "d /var/backup/atuin 0700 root root -"
          "d /var/backup/miniflux 0700 root root -"
        ];

        services.restic-backups-proton.unitConfig.OnFailure = "backup-failure-notify@%n.service";
      };

      # Backup deduplicado e criptografado (Restic) enviado ao Proton Drive via rclone
      services.restic.backups.proton = {
        initialize = true;
        repository = "rclone:proton:backups-restic";
        rcloneConfigFile = "/var/lib/rclone/rclone.conf";
        passwordFile = config.sops.secrets."vault_mirror/backup_passphrase".path;

        paths = [
          "/var/backup/vaultwarden"
          "/var/lib/vaultwarden"
          "/var/backup/forgejo"
          "/var/backup/atuin"
          "/var/backup/miniflux"
          "/var/lib/karakeep"
          "/var/lib/netbird"
          "/var/lib/technitium/dns"
          "/var/lib/traefik"
        ];

        exclude = [
          "/var/backup/vaultwarden/archives"
          "/var/backup/vaultwarden/sends"
          "/var/lib/vaultwarden/icon_cache"
          "/var/backup/netbird-dns/archives"
        ];

        checkOpts = [ "--with-cache" ];

        timerConfig = {
          OnCalendar = "05:00";
          Persistent = true;
          RandomizedDelaySec = "15m";
        };

        pruneOpts = [
          "--keep-daily 7"
          "--keep-weekly 4"
          "--keep-monthly 6"
        ];

        backupPrepareCommand = ''
          umask 0077
          install -d -m 0700 /var/backup/atuin /var/backup/miniflux
          ${pkgs.util-linux}/bin/runuser -u postgres -- ${config.services.postgresql.package}/bin/pg_dump atuin > /var/backup/atuin/atuin.sql
          ${pkgs.util-linux}/bin/runuser -u postgres -- ${config.services.postgresql.package}/bin/pg_dump miniflux > /var/backup/miniflux/miniflux.sql
        '';

        # Preserva acesso do grupo rclone-backup após eventual rotação de token do rclone
        backupCleanupCommand = ''
          chmod 660 /var/lib/rclone/rclone.conf 2>/dev/null || true
        '';
      };
    };
}
