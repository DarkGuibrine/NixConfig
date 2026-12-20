{ config, ... }:
let
  inherit (config) inventory;
in
{
  flake.modules.nixos.omega =
    { pkgs, ... }:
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
            OXICLOUD_TRUST_PROXY_CIDR = "127.0.0.0/8";
            OXICLOUD_STORAGE_PATH = "/var/lib/oxicloud/storage";
            OXICLOUD_TEMP_DIR = "/var/lib/oxicloud/tmp";
            OXICLOUD_DB_CONNECTION_STRING = "postgresql:///oxicloud?host=/run/postgresql";
            OXICLOUD_AUTH_METHODS = "password";
            OXICLOUD_DISABLE_REGISTRATION = "true";
            OXICLOUD_DEFAULT_USER_QUOTA_BYTES = "0";
            OXICLOUD_DEFAULT_ADMIN_QUOTA_BYTES = "0";
            OXICLOUD_DEFAULT_SHARED_DRIVE_QUOTA_BYTES = "0";
            MIMALLOC_PURGE_DELAY = "0";
          };

          serviceConfig = {
            User = "oxicloud";
            Group = "oxicloud";
            WorkingDirectory = "/var/lib/oxicloud";
            ExecStart = "${pkgs.oxicloud}/bin/oxicloud";
            Restart = "on-failure";
            RestartSec = 5;

            ProtectSystem = "strict";
            ProtectHome = true;
            PrivateTmp = true;
            PrivateDevices = true;
            NoNewPrivileges = true;
            CapabilityBoundingSet = "";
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
