# Helper reutilizável para sincronização de backups criptografados (age) com Proton Drive e Dropbox via rclone + sops.
# Arquivos com prefixo `_` são ignorados pelo import-tree e importados explicitamente onde usados.
{
  config,
  inventory,
  pkgs,
  serviceName,
  templateName,
  user,
  group ? user,
  remoteDir,
  sourcePathExpr,
  prepareScript ? "",
  localPruneScript ? "",
  enableDropbox ? true,
  dropboxRetention ? "7d",
  protonRetention ? "30d",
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
    description =
      if enableDropbox then
        "Upload ${serviceName} backup to Proton Drive and Dropbox and prune old remote files"
      else
        "Upload ${serviceName} backup to Proton Drive and prune old remote files";
    unitConfig.OnFailure = "backup-failure-notify@%n.service";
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
      User = user;
      Group = group;
      SupplementaryGroups = [ "rclone-backup" ];
      UMask = "0007";
      EnvironmentFile = config.sops.templates.${templateName}.path;
      ExecStart = "${pkgs.writeShellScript serviceName ''
        set -euo pipefail
        ${prepareScript}
        ${localPruneScript}
        umask 0007

        SOURCE_FILE=${sourcePathExpr}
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
            trap 'chmod 660 "$RCLONE_CONF" "$RCLONE_LOCK" 2>/dev/null || true' EXIT
            ${pkgs.rclone}/bin/rclone --config "$RCLONE_CONF" delete --min-age ${protonRetention} proton:backups/${remoteDir}/ || true
            ${pkgs.rclone}/bin/rclone --config "$RCLONE_CONF" copy --protondrive-replace-existing-draft=true "$ENCRYPTED_FILE" proton:backups/${remoteDir}/
            chmod 660 "$RCLONE_CONF" "$RCLONE_LOCK" 2>/dev/null || true
          ) 9>"$RCLONE_LOCK" && PROTON_OK=1 || echo "Erro ao enviar backup para o Proton Drive" >&2
        fi

        ${
          if enableDropbox then
            ''
              {
                # Remove dumps legados do Forgejo no Dropbox para liberar cota da conta
                ${pkgs.rclone}/bin/rclone purge dropbox:/backups/forgejo 2>/dev/null || true
                ${pkgs.rclone}/bin/rclone delete --min-age ${dropboxRetention} dropbox:/backups/${remoteDir}/ || true
                ${pkgs.rclone}/bin/rclone copy "$ENCRYPTED_FILE" dropbox:/backups/${remoteDir}/
              } && DROPBOX_OK=1 || echo "Erro ao enviar backup para o Dropbox" >&2

              if [ "$HAS_PROTON" -eq 1 ]; then
                [ "$PROTON_OK" -eq 1 ] && [ "$DROPBOX_OK" -eq 1 ]
              else
                [ "$DROPBOX_OK" -eq 1 ]
              fi
            ''
          else
            ''
              # Garante limpeza de dumps antigos desta rotina caso existam no Dropbox
              ${pkgs.rclone}/bin/rclone purge dropbox:/backups/${remoteDir} 2>/dev/null || true
              [ "$HAS_PROTON" -eq 1 ] && [ "$PROTON_OK" -eq 1 ]
            ''
        }
      ''}";
    };
  };
}
