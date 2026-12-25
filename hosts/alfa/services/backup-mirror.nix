{
  flake.modules.nixos.alfa =
    {
      pkgs,
      ...
    }:
    let
      sshOptions = "-i /home/gui/.ssh/id_ed25519 -o IdentityAgent=none -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=yes";
    in
    {
      systemd = {
        tmpfiles.rules = [
          "d /var/backups 0755 root root -"
          "z /var/backups 0755 root root -"
          "d /var/backups/restic-mirror 0700 gui users -"
          "z /var/backups/restic-mirror 0700 gui users -"
        ];

        services.restic-mirror-pull = {
          description = "Pull the second-copy Restic mirror from omega";
          after = [ "network-online.target" ];
          wants = [ "network-online.target" ];
          unitConfig = {
            OnFailure = "backup-failure-notify@%n.service";
            OnSuccess = "backup-success-status@%n.service";
          };
          path = [
            pkgs.coreutils
            pkgs.gnugrep
            pkgs.openssh
            pkgs.rsync
          ];
          serviceConfig = {
            Type = "oneshot";
            User = "gui";
            Group = "users";
            Environment = [ "HOME=/home/gui" ];
            ExecStart = pkgs.writeShellScript "restic-mirror-pull" ''
              set -euo pipefail
              marker=$(${pkgs.openssh}/bin/ssh ${sshOptions} nixos@omega 'cat /var/backups/restic-mirror/.mirror-ok 2>/dev/null || true')
              if ! [[ "$marker" =~ ^[0-9]+$ ]]; then
                echo "Marcador do espelho ausente ou inválido no omega" >&2
                exit 1
              fi
              now=$(${pkgs.coreutils}/bin/date +%s)
              if [ $((now - marker)) -gt 90000 ]; then
                echo "Espelho do omega desatualizado há mais de 25 horas" >&2
                exit 1
              fi
              ${pkgs.rsync}/bin/rsync -rlpt --delete --exclude='/.mirror-ok' \
                -e "${pkgs.openssh}/bin/ssh ${sshOptions}" \
                nixos@omega:/var/backups/restic-mirror/ /var/backups/restic-mirror/
              printf '%s\n' "$marker" > /var/backups/restic-mirror/.mirror-ok
              ${pkgs.coreutils}/bin/chmod 0600 /var/backups/restic-mirror/.mirror-ok
            '';
          };
        };

        timers.restic-mirror-pull = {
          description = "Daily pull of the Restic mirror from omega";
          wantedBy = [ "timers.target" ];
          timerConfig = {
            OnCalendar = "08:15";
            Persistent = true;
            RandomizedDelaySec = "15m";
          };
        };
      };
    };
}
