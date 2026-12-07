# Template reutilizável de alerta via ntfy para falhas de serviços/backups (`OnFailure`).
_: {
  flake.modules.nixos.alerts =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.services.infraAlerts;
    in
    {
      options.services.infraAlerts = {
        ntfyUrl = lib.mkOption {
          type = lib.types.str;
          default = "http://127.0.0.1:2586";
          description = "URL base da instância ntfy que recebe os alertas.";
        };
        topic = lib.mkOption {
          type = lib.types.str;
          default = "infra-alerts";
          description = "Tópico do ntfy onde os alertas críticos são publicados.";
        };
        hostLabel = lib.mkOption {
          type = lib.types.str;
          default = config.networking.hostName;
          description = "Identificador do host exibido no título do alerta.";
        };
      };

      config.systemd.services."backup-failure-notify@" = {
        description = "Log critical alert and push notification on failure for %i";
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${pkgs.writeShellScript "backup-failure-notify" ''
            MSG="ALERTA CRÍTICO: Falha na rotina $1 em $(hostname)"
            ${pkgs.systemd}/bin/systemd-cat -t backup-alert -p crit echo "$MSG"
            ${pkgs.curl}/bin/curl -fsS -m 5 \
              -H "Title: Falha de Servico/Backup (${cfg.hostLabel})" \
              -H "Priority: urgent" \
              -H "Tags: rotating_light,skull" \
              -d "$MSG" \
              "${cfg.ntfyUrl}/${cfg.topic}" >/dev/null 2>&1 || true
          ''} %i";
        };
      };
    };
}
