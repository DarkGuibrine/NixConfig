{ config, ... }:
let
  inherit (config) inventory;
in
{
  flake.modules.nixos.omega =
    { config, pkgs, ... }:
    {
      users = {
        groups.oxicloud = { };
        users.oxicloud = {
          isSystemUser = true;
          group = "oxicloud";
        };
      };

      # Acesso por peer auth no socket local (`/run/postgresql`): sem senha de
      # banco em `environment` nem no /nix/store.
      services.postgresql = {
        ensureDatabases = [ "oxicloud" ];
        ensureUsers = [
          {
            name = "oxicloud";
            ensureDBOwnership = true;
          }
        ];
      };

      systemd = {
        tmpfiles.rules = [
          "d /var/lib/oxicloud 0700 oxicloud oxicloud -"
          "d /var/lib/oxicloud/storage 0700 oxicloud oxicloud -"
          "d /var/lib/oxicloud/storage/.uploads 0700 oxicloud oxicloud -"
          "d /var/lib/oxicloud/tmp 0700 oxicloud oxicloud -"
        ];

        services.oxicloud = {
          description = "OxiCloud self-hosted cloud storage";
          wantedBy = [ "multi-user.target" ];
          requires = [ "postgresql.target" ];
          after = [
            "network.target"
            "postgresql.target"
          ];
          unitConfig.OnFailure = "backup-failure-notify@%n.service";

          environment = {
            OXICLOUD_SERVER_HOST = "127.0.0.1";
            OXICLOUD_SERVER_PORT = "8086";
            OXICLOUD_BASE_URL = "https://cloud.${inventory.domain}";
            OXICLOUD_COOKIE_SECURE = "true";
            OXICLOUD_TRUST_PROXY_CIDR = "127.0.0.1/32,::1/128";
            OXICLOUD_DPOP_MODE = "opportunistic";
            OXICLOUD_AUTH_METHODS = "password";
            OXICLOUD_DISABLE_REGISTRATION = "true";
            # Sem SMTP configurado, fecha criação de convidados externos.
            OXICLOUD_ALLOW_EXTERNAL_USERS = "false";
            OXICLOUD_EXPOSE_SYSTEM_USERS = "false";
            OXICLOUD_DEFAULT_LOCALE = "pt";

            OXICLOUD_STORAGE_PATH = "/var/lib/oxicloud/storage";
            # Mesmo dataset ZFS de `.blobs/` para promoção atômica via `rename(2)` e fora do tmpfs.
            OXICLOUD_CHUNK_DIR = "/var/lib/oxicloud/storage/.uploads";
            OXICLOUD_TEMP_DIR = "/var/lib/oxicloud/tmp";
            OXICLOUD_DEFAULT_USER_QUOTA_BYTES = "0";
            OXICLOUD_DEFAULT_ADMIN_QUOTA_BYTES = "0";
            OXICLOUD_DEFAULT_SHARED_DRIVE_QUOTA_BYTES = "0";

            OXICLOUD_ENABLE_WEBDAV = "true";
            OXICLOUD_ENABLE_CALDAV = "true";
            OXICLOUD_ENABLE_CARDDAV = "true";
            # Habilita `/remote.php/dav/`, Login Flow v2, uploads em chunks e `X-OC-Mtime`.
            OXICLOUD_ENABLE_NEXTCLOUD = "true";

            OXICLOUD_DB_CONNECTION_STRING = "postgresql:///oxicloud?host=/run/postgresql";
            OXICLOUD_DB_MAX_CONNECTIONS = "16";
            OXICLOUD_DB_MIN_CONNECTIONS = "2";
            OXICLOUD_DB_MAINTENANCE_MAX_CONNECTIONS = "4";
            OXICLOUD_DB_MAINTENANCE_MIN_CONNECTIONS = "1";

            OXICLOUD_METRICS_LISTEN = "127.0.0.1:9186";
            OXICLOUD_WEBHOOK_URL = config.services.infraAlerts.ntfyUrl;
            OXICLOUD_WEBHOOK_FORMAT = "ntfy";
            OXICLOUD_WEBHOOK_TARGET = config.services.infraAlerts.topic;
            OXICLOUD_JOBS_NOTIFY_MIN_SEVERITY = "inconsistent";

            MIMALLOC_PURGE_DELAY = "0";
            MIMALLOC_ALLOW_LARGE_OS_PAGES = "0";
          };

          serviceConfig = {
            User = "oxicloud";
            Group = "oxicloud";
            WorkingDirectory = "/var/lib/oxicloud";
            ExecStart = "${pkgs.oxicloud}/bin/oxicloud";
            Restart = "on-failure";
            RestartSec = 5;
            UMask = "0077";
            LimitNOFILE = 65536;

            ProtectSystem = "strict";
            ProtectHome = true;
            PrivateTmp = true;
            PrivateDevices = true;
            ProtectKernelTunables = true;
            ProtectKernelModules = true;
            ProtectKernelLogs = true;
            ProtectControlGroups = true;
            ProtectClock = true;
            ProtectHostname = true;
            ProtectProc = "invisible";
            ProcSubset = "pid";
            NoNewPrivileges = true;
            CapabilityBoundingSet = "";
            RestrictNamespaces = true;
            RestrictRealtime = true;
            RestrictSUIDSGID = true;
            LockPersonality = true;
            SystemCallArchitectures = "native";
            SystemCallFilter = [
              "@system-service"
              "~@privileged"
              "~@resources"
            ];
            RestrictAddressFamilies = [
              "AF_INET"
              "AF_INET6"
              "AF_UNIX"
            ];
            ReadWritePaths = [ "/var/lib/oxicloud" ];
          };
        };
      };
    };
}
