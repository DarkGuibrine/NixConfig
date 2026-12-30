{
  flake.modules.nixos.omega =
    {
      config,
      pkgs,
      ...
    }:
    {
      systemd = {
        # /var/backup precisa de 0755 para permitir travessia aos usuários de sistema
        # (vaultwarden e forgejo) até seus subdiretórios isolados (0770/0750), mantendo
        # 0700 estrito apenas nos diretórios de dumps gerados como root.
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
          "d /var/backups 0755 root root -"
          "z /var/backups 0755 root root -"
          "d /var/backups/restic-mirror 2750 root users -"
          "z /var/backups/restic-mirror 2750 root users -"
        ];

        services = {
          restic-backups-proton.unitConfig = {
            OnFailure = "backup-failure-notify@%n.service";
            OnSuccess = "backup-success-status@%n.service";
          };

          restic-check-proton-read = {
            description = "Weekly Restic integrity check reading a data subset from Proton Drive";
            after = [ "network-online.target" ];
            wants = [ "network-online.target" ];
            unitConfig = {
              OnFailure = "backup-failure-notify@%n.service";
              OnSuccess = "backup-success-status@%n.service";
            };
            path = [
              pkgs.rclone
              pkgs.restic
            ];
            environment = {
              RCLONE_CONFIG = "/var/lib/rclone/rclone.conf";
              RESTIC_REPOSITORY = "rclone:proton:backups-restic";
              RESTIC_PASSWORD_FILE = config.sops.secrets."vault_mirror/backup_passphrase".path;
              RESTIC_CACHE_DIR = "/var/cache/restic-backups-proton";
            };
            serviceConfig = {
              Type = "oneshot";
              User = "root";
              ExecStart = "${pkgs.restic}/bin/restic check --read-data-subset=1/7 --with-cache";
            };
          };

          restic-mirror-sync = {
            description = "Mirror Restic repository from Proton Drive to local disk";
            after = [
              "network-online.target"
              "restic-backups-proton.service"
            ];
            wants = [ "network-online.target" ];
            unitConfig = {
              OnFailure = "backup-failure-notify@%n.service";
              OnSuccess = "backup-success-status@%n.service";
            };
            path = [
              pkgs.rclone
              pkgs.coreutils
              pkgs.util-linux
            ];
            script = ''
              set -euo pipefail
              umask 0027
              ${pkgs.coreutils}/bin/install -d -m 2750 -o root -g users /var/backups/restic-mirror
              exec 9>/var/lib/rclone/rclone.lock
              ${pkgs.util-linux}/bin/flock -x 9
              ${pkgs.rclone}/bin/rclone --config /var/lib/rclone/rclone.conf sync \
                --exclude '/locks/**' --exclude '/.mirror-ok' \
                proton:backups-restic /var/backups/restic-mirror
              ${pkgs.coreutils}/bin/date +%s > /var/backups/restic-mirror/.mirror-ok
              ${pkgs.coreutils}/bin/chmod 0640 /var/backups/restic-mirror/.mirror-ok
              ${pkgs.coreutils}/bin/chmod 660 /var/lib/rclone/rclone.conf /var/lib/rclone/rclone.lock 2>/dev/null || true
            '';
            serviceConfig = {
              Type = "oneshot";
              User = "root";
              Group = "root";
            };
          };
        };

        timers = {
          restic-check-proton-read = {
            description = "Weekly Restic read-data-subset check";
            wantedBy = [ "timers.target" ];
            timerConfig = {
              OnCalendar = "Sun *-*-* 06:30:00";
              Persistent = true;
              RandomizedDelaySec = "30m";
            };
          };

          restic-mirror-sync = {
            description = "Daily local mirror of Restic repository";
            wantedBy = [ "timers.target" ];
            timerConfig = {
              OnCalendar = "07:30";
              Persistent = true;
              RandomizedDelaySec = "15m";
            };
          };
        };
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
          "/var/lib/netbird/config.yaml"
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
