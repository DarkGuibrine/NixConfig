{
  hosts.omega.nixos =
    {
      config,
      pkgs,
      ...
    }:
    {
      # Backup deduplicado e criptografado (Restic) enviado ao Proton Drive via rclone
      services.restic.backups.proton = {
        initialize = true;
        repository = "rclone:proton:backups-restic";
        rcloneConfigFile = "/var/lib/rclone/rclone.conf";
        passwordFile = config.sops.secrets."vault_mirror/backup_passphrase".path;

        paths = [
          "/var/backup/vaultwarden"
          "/var/backup/forgejo"
          "/var/backup/atuin"
          "/var/lib/netbird"
          "/var/lib/technitium/dns"
        ];

        exclude = [
          "/var/backup/vaultwarden/archives"
          "/var/backup/vaultwarden/sends"
          "/var/backup/netbird-dns/archives"
        ];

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
          mkdir -p /var/backup/atuin
          ${pkgs.util-linux}/bin/runuser -u postgres -- ${config.services.postgresql.package}/bin/pg_dump atuin > /var/backup/atuin/atuin.sql
        '';

        # Preserva acesso do grupo rclone-backup após eventual rotação de token do rclone
        backupCleanupCommand = ''
          chmod 660 /var/lib/rclone/rclone.conf 2>/dev/null || true
        '';
      };

      systemd.services.restic-backups-proton.unitConfig.OnFailure = "backup-failure-notify@%n.service";
    };
}
