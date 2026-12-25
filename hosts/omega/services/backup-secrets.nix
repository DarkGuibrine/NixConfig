{
  flake.modules.nixos.omega =
    {
      pkgs,
      ...
    }:
    {
      systemd.timers.host-secrets-backup = {
        description = "Daily backup of SSH host keys and rclone config";
        wantedBy = [ "timers.target" ];
        timerConfig = {
          OnCalendar = "03:30";
          Persistent = true;
          RandomizedDelaySec = "5m";
        };
      };

      services.cloudBackup.jobs.host-secrets-backup = {
        user = "root";
        remoteDir = "host-secrets";
        protonRetention = "30d";
        dropboxRetention = "30d";
        prepareScript = ''
          umask 0077
          BACKUP_DIR="/var/backup/host-secrets"
          ${pkgs.coreutils}/bin/install -d -m 0700 "$BACKUP_DIR"
          TIMESTAMP=$(${pkgs.coreutils}/bin/date +"%Y-%m-%dT%H-%M-%S")
          ARCHIVE_PATH="$BACKUP_DIR/host-secrets-$TIMESTAMP.tar.gz"
          ${pkgs.gnutar}/bin/tar -czf "$ARCHIVE_PATH" \
            /etc/ssh/ssh_host_* \
            /var/lib/rclone/rclone.conf
        '';
        sourcePathExpr = ''"$ARCHIVE_PATH"'';
        localPruneScript = ''
          ${pkgs.findutils}/bin/find "$BACKUP_DIR" -maxdepth 1 -type f -name "host-secrets-*.tar.gz" -mtime +30 -delete
        '';
      };
    };
}
