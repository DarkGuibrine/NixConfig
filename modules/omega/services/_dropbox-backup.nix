# Helper reutilizável para sincronização de backups com o Dropbox via rclone + sops.
# Arquivos com prefixo `_` são ignorados pelo import-tree e importados explicitamente.
{
  config,
  pkgs,
  serviceName,
  templateName,
  user,
  group ? user,
  remoteDir,
  sourcePathExpr,
  prepareScript ? "",
  localPruneScript ? "",
}:
{
  sops = {
    secrets = {
      "vaultwarden/dropbox_refresh_token" = { };
      "vaultwarden/dropbox_app_key" = { };
      "vaultwarden/dropbox_app_secret" = { };
    };

    templates.${templateName} = {
      content = ''
        RCLONE_CONFIG_DROPBOX_TYPE=dropbox
        RCLONE_CONFIG_DROPBOX_CLIENT_ID=${config.sops.placeholder."vaultwarden/dropbox_app_key"}
        RCLONE_CONFIG_DROPBOX_CLIENT_SECRET=${config.sops.placeholder."vaultwarden/dropbox_app_secret"}
        RCLONE_CONFIG_DROPBOX_TOKEN='{"access_token":"","token_type":"bearer","refresh_token":"${
          config.sops.placeholder."vaultwarden/dropbox_refresh_token"
        }","expiry":"0001-01-01T00:00:00Z"}'
      '';
      owner = user;
      inherit group;
    };
  };

  systemd.services.${serviceName} = {
    description = "Upload ${serviceName} backup to Dropbox and prune old remote files";
    unitConfig.OnFailure = "backup-failure-notify@%n.service";
    path = with pkgs; [
      coreutils
      findutils
      gnutar
      gzip
      rclone
    ];
    serviceConfig = {
      Type = "oneshot";
      User = user;
      Group = group;
      EnvironmentFile = config.sops.templates.${templateName}.path;
      ExecStart = "${pkgs.writeShellScript serviceName ''
        set -euo pipefail
        ${prepareScript}
        ${localPruneScript}
        ${pkgs.rclone}/bin/rclone delete --min-age 30d dropbox:/backups/${remoteDir}/ || true
        ${pkgs.rclone}/bin/rclone copy ${sourcePathExpr} dropbox:/backups/${remoteDir}/
      ''}";
    };
  };
}
