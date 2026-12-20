{
  flake.modules.nixos.omega =
    {
      config,
      pkgs,
      ...
    }:
    {
      # /var/backup precisa de 0755 para permitir travessia aos usuários de sistema
      # (vaultwarden e forgejo) até seus subdiretórios isolados (0770/0750), mantendo
      # 0700 estrito apenas nos diretórios de dumps gerados como root.
      systemd = {
        tmpfiles.rules = [
          "d /var/backup 0755 root root -"
          "z /var/backup 0755 root root -"
          "d /var/backup/atuin 0700 root root -"
          "z /var/backup/atuin 0700 root root -"
          "d /var/backup/miniflux 0700 root root -"
          "z /var/backup/miniflux 0700 root root -"
          "d /var/backup/oxicloud 0700 root root -"
          "z /var/backup/oxicloud 0700 root root -"
          "d /var/backup/netbird-dns 0700 root root -"
          "z /var/backup/netbird-dns 0700 root root -"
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
          "/var/backup/oxicloud"
          "/var/lib/karakeep"
          "/var/lib/darkgui-site"
          "/var/lib/netbird"
          "/var/lib/technitium/dns"
          "/var/lib/traefik"
          "/var/lib/grafana"
          "/var/lib/oxicloud"
        ];

        exclude = [
          "/var/backup/vaultwarden/archives"
          "/var/backup/vaultwarden/sends"
          "/var/lib/vaultwarden/icon_cache"
          "/var/backup/netbird-dns/archives"
          "/var/lib/oxicloud/tmp"
          "/var/lib/oxicloud/storage/.uploads"
          # Cache DNS persistente: regenera sozinho e infla o snapshot sem valor de restore.
          "/var/lib/technitium/dns/cache.bin"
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
          "--group-by host"
        ];

        backupPrepareCommand = ''
          umask 0077
          install -d -m 0700 /var/backup/atuin /var/backup/miniflux /var/backup/oxicloud
          ${pkgs.util-linux}/bin/runuser -u postgres -- ${config.services.postgresql.package}/bin/pg_dump atuin > /var/backup/atuin/atuin.sql
          ${pkgs.util-linux}/bin/runuser -u postgres -- ${config.services.postgresql.package}/bin/pg_dump miniflux > /var/backup/miniflux/miniflux.sql
          ${pkgs.util-linux}/bin/runuser -u postgres -- ${config.services.postgresql.package}/bin/pg_dump oxicloud > /var/backup/oxicloud/oxicloud.sql
        '';

        # Preserva acesso do grupo rclone-backup após eventual rotação de token do rclone
        backupCleanupCommand = ''
          chmod 660 /var/lib/rclone/rclone.conf 2>/dev/null || true
        '';
      };
    };
}
