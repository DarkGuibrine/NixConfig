{
  # Web UI para inspecionar, navegar e restaurar snapshots Restic no Proton Drive.
  # Exposta apenas na malha NetBird via Traefik (`https://backups.darkgui.com.br`).
  flake.modules.nixos.omega =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      externalConfig = pkgs.writeText "backrest-external-config.json" (
        builtins.toJSON {
          instance = "omega-backup";
          auth = {
            users = [
              {
                name = "admin";
                passwordBcrypt = "\${file:\${CREDENTIALS_DIRECTORY}/admin-bcrypt}";
              }
            ];
          };
          repos = [
            {
              id = "proton-backups";
              uri = "rclone:proton:backups-restic";
              password = "\${file:\${CREDENTIALS_DIRECTORY}/repo-password}";
              autoInitialize = false;
            }
          ];
          plans = [ ];
        }
      );
    in
    {
      sops.secrets."admin_password_hash" = {
        sopsFile = ../../../secrets/backrest.yaml;
        owner = "root";
        group = "root";
        mode = "0400";
      };

      users = {
        groups.backrest = { };
        users.backrest = {
          isSystemUser = true;
          group = "backrest";
          extraGroups = [ "rclone-backup" ];
          home = "/var/lib/backrest";
        };
      };

      systemd = {
        tmpfiles.rules = [
          "d /var/lib/backrest 0750 backrest backrest -"
          "d /var/lib/backrest/restores 0700 backrest backrest -"
          "d /var/cache/backrest 0750 backrest backrest -"
        ];

        services.backrest = {
          description = "Backrest Web UI for Restic backups";
          after = [ "network-online.target" ];
          wants = [ "network-online.target" ];
          wantedBy = [ "multi-user.target" ];
          unitConfig.OnFailure = "backup-failure-notify@%n.service";
          path = with pkgs; [
            openssh
            rclone
            restic
          ];
          environment = {
            BACKREST_PORT = "127.0.0.1:9898";
            BACKREST_DATA = "/var/lib/backrest";
            BACKREST_CONFIG = "/var/lib/backrest/config.json";
            BACKREST_EXTERNAL_CONFIG = externalConfig;
            BACKREST_RESTIC_COMMAND = lib.getExe pkgs.restic;
            XDG_CACHE_HOME = "/var/cache/backrest";
            RCLONE_CONFIG = "/var/lib/rclone/rclone.conf";
          };
          serviceConfig = {
            ExecStart = lib.getExe pkgs.backrest;
            LoadCredential = [
              "repo-password:${config.sops.secrets."vault_mirror/backup_passphrase".path}"
              "admin-bcrypt:${config.sops.secrets."admin_password_hash".path}"
            ];
            User = "backrest";
            Group = "backrest";
            SupplementaryGroups = [ "rclone-backup" ];
            Restart = "on-failure";
            RestartSec = "5s";
            NoNewPrivileges = true;
            PrivateTmp = true;
            PrivateDevices = true;
            ProtectHome = true;
            ProtectSystem = "strict";
            ReadWritePaths = [
              "/var/lib/backrest"
              "/var/cache/backrest"
              "/var/lib/rclone"
            ];
          };
        };
      };
    };
}
