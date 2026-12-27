# Envio de backups criptografados (age) ao Proton Drive e Dropbox via rclone + sops.
# Cada serviço declara `services.cloudBackup.jobs.<unit>`; a feature gera unit e template.
{ config, ... }:
let
  inherit (config) inventory;
in
{
  flake.modules.nixos.cloud-backup =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib) mkOption types;
      cfg = config.services.cloudBackup;
      dropboxJobs = lib.filterAttrs (_: job: job.enableDropbox) cfg.jobs;

      jobType = types.submodule (
        { name, config, ... }:
        {
          options = {
            templateName = mkOption {
              type = types.str;
              default = "${name}.env";
              description = "Template sops com as credenciais do Dropbox.";
            };
            user = mkOption { type = types.str; };
            group = mkOption {
              type = types.str;
              default = config.user;
            };
            remoteDir = mkOption {
              type = types.str;
              description = "Subpasta em `backups/` nos remotos.";
            };
            sourcePathExpr = mkOption {
              type = types.str;
              description = "Expressão shell com o arquivo a criptografar e enviar.";
            };
            prepareScript = mkOption {
              type = types.lines;
              default = "";
            };
            localPruneScript = mkOption {
              type = types.lines;
              default = "";
            };
            enableDropbox = mkOption {
              type = types.bool;
              default = true;
            };
            dropboxRetention = mkOption {
              type = types.str;
              default = "7d";
            };
            protonRetention = mkOption {
              type = types.str;
              default = "30d";
            };
          };
        }
      );

      mkService = serviceName: job: {
        description =
          if job.enableDropbox then
            "Upload ${serviceName} backup to Proton Drive and Dropbox and prune old remote files"
          else
            "Upload ${serviceName} backup to Proton Drive and prune old remote files";
        unitConfig = {
          OnFailure = "backup-failure-notify@%n.service";
          OnSuccess = "backup-success-status@%n.service";
        };
        path = with pkgs; [
          age
          coreutils
          findutils
          gnugrep
          gnutar
          gzip
          rclone
          util-linux
        ];
        serviceConfig = {
          Type = "oneshot";
          User = job.user;
          Group = job.group;
          SupplementaryGroups = lib.optional (job.user != "root") "rclone-backup";
          UMask = "0007";
          ExecStart = "${pkgs.writeShellScript serviceName ''
            set -euo pipefail
            ${job.prepareScript}
            ${job.localPruneScript}
            umask 0007

            SOURCE_FILE=${job.sourcePathExpr}
            ENCRYPTED_FILE="$SOURCE_FILE.age"
            ${pkgs.age}/bin/age ${
              builtins.concatStringsSep " " (map (k: "-r ${k}") inventory.ageKeys)
            } -o "$ENCRYPTED_FILE" "$SOURCE_FILE"
            trap 'rm -f "$ENCRYPTED_FILE"' EXIT

            RCLONE_CONF="/var/lib/rclone/rclone.conf"
            RCLONE_LOCK="/var/lib/rclone/rclone.lock"
            HAS_PROTON=0
            PROTON_OK=0
            DROPBOX_OK=0

            if [ -s "$RCLONE_CONF" ] && grep -q '^\[proton\]' "$RCLONE_CONF"; then
              HAS_PROTON=1
              (
                flock -x 9
                ${pkgs.rclone}/bin/rclone --config "$RCLONE_CONF" copy --protondrive-replace-existing-draft=true "$ENCRYPTED_FILE" proton:backups/${job.remoteDir}/
                ${pkgs.rclone}/bin/rclone --config "$RCLONE_CONF" delete --min-age ${job.protonRetention} proton:backups/${job.remoteDir}/
                printf 'job=${serviceName}\nremote=proton:backups/${job.remoteDir}\nsource=%s\nupdated_at=%s\n' \
                  "$(${pkgs.coreutils}/bin/basename "$SOURCE_FILE")" "$(${pkgs.coreutils}/bin/date -Is)" \
                  | ${pkgs.rclone}/bin/rclone --config "$RCLONE_CONF" rcat --protondrive-replace-existing-draft=true proton:backups/_status/${job.remoteDir}.txt
                chmod 660 "$RCLONE_CONF" "$RCLONE_LOCK" 2>/dev/null || true
              ) 9>"$RCLONE_LOCK" && PROTON_OK=1 || echo "Erro ao enviar backup para o Proton Drive" >&2
            fi

            ${
              if job.enableDropbox then
                ''
                  {
                    ${pkgs.rclone}/bin/rclone copy "$ENCRYPTED_FILE" dropbox:/backups/${job.remoteDir}/
                    ${pkgs.rclone}/bin/rclone delete --min-age ${job.dropboxRetention} dropbox:/backups/${job.remoteDir}/
                  } && DROPBOX_OK=1 || echo "Erro ao enviar backup para o Dropbox" >&2

                  if [ "$HAS_PROTON" -eq 1 ]; then
                    [ "$PROTON_OK" -eq 1 ] && [ "$DROPBOX_OK" -eq 1 ]
                  else
                    [ "$DROPBOX_OK" -eq 1 ]
                  fi
                ''
              else
                ''
                  [ "$HAS_PROTON" -eq 1 ] && [ "$PROTON_OK" -eq 1 ]
                ''
            }
          ''}";
        }
        // lib.optionalAttrs job.enableDropbox {
          EnvironmentFile = config.sops.templates.${job.templateName}.path;
        };
      };
    in
    {
      options.services.cloudBackup.jobs = mkOption {
        type = types.attrsOf jobType;
        default = { };
        description = "Jobs de backup remoto; o nome do atributo é o nome da unit systemd.";
      };

      config = {
        sops = lib.mkIf (dropboxJobs != { }) {
          secrets = {
            "vaultwarden/dropbox_refresh_token" = { };
            "vaultwarden/dropbox_app_key" = { };
            "vaultwarden/dropbox_app_secret" = { };
          };

          templates = lib.mapAttrs' (
            _: job:
            lib.nameValuePair job.templateName {
              content = ''
                RCLONE_CONFIG_DROPBOX_TYPE=dropbox
                RCLONE_CONFIG_DROPBOX_CLIENT_ID=${config.sops.placeholder."vaultwarden/dropbox_app_key"}
                RCLONE_CONFIG_DROPBOX_CLIENT_SECRET=${config.sops.placeholder."vaultwarden/dropbox_app_secret"}
                RCLONE_CONFIG_DROPBOX_TOKEN='{"access_token":"","token_type":"bearer","refresh_token":"${
                  config.sops.placeholder."vaultwarden/dropbox_refresh_token"
                }","expiry":"0001-01-01T00:00:00Z"}'
              '';
              owner = job.user;
              inherit (job) group;
            }
          ) dropboxJobs;
        };

        systemd.services = lib.mapAttrs mkService cfg.jobs;
      };
    };
}
