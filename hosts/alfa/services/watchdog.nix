{
  config,
  ...
}:
let
  inherit (config) inventory;
in
{
  flake.modules.nixos.alfa =
    {
      config,
      pkgs,
      ...
    }:
    let
      topic = config.services.infraAlerts.topic;
    in
    {
      systemd = {
        services.omega-watchdog = {
          description = "External watchdog for omega backup UI";
          after = [ "network-online.target" ];
          wants = [ "network-online.target" ];
          path = [
            pkgs.coreutils
            pkgs.curl
            pkgs.libnotify
            pkgs.systemd
            pkgs.util-linux
          ];
          serviceConfig = {
            Type = "oneshot";
            ExecStart = pkgs.writeShellScript "omega-watchdog" ''
              set -euo pipefail
              url="https://backups.${inventory.domain}/readyz"
              state="/run/omega-watchdog-last-alert"
              if ${pkgs.curl}/bin/curl -fsS --max-time 15 --retry 2 --retry-delay 5 "$url" >/dev/null 2>&1; then
                rm -f "$state"
                exit 0
              fi
              msg="Backups/omega inacessíveis em $(${pkgs.coreutils}/bin/date -Is)"
              ${pkgs.systemd}/bin/systemd-cat -t omega-watchdog -p crit echo "$msg"
              ${pkgs.curl}/bin/curl -fsS -m 5 \
                -H "Title: Watchdog externo (Alfa)" \
                -H "Priority: urgent" \
                -H "Tags: rotating_light,skull" \
                -d "$msg" \
                "http://${inventory.netbirdIps.omega}:2586/${topic}" >/dev/null 2>&1 || true
              now=$(${pkgs.coreutils}/bin/date +%s)
              last=0
              if [ -f "$state" ]; then last=$(cat "$state" || echo 0); fi
              if [ $((now - last)) -ge 3600 ]; then
                gui_uid="$(${pkgs.coreutils}/bin/id -u gui)"
                ${pkgs.util-linux}/bin/runuser -u gui -- ${pkgs.coreutils}/bin/env \
                  XDG_RUNTIME_DIR="/run/user/$gui_uid" \
                  DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$gui_uid/bus" \
                  ${pkgs.libnotify}/bin/notify-send -u critical -a "Watchdog omega" \
                  "Backups/omega inacessíveis" "$msg" >/dev/null 2>&1 || true
                echo "$now" > "$state"
              fi
            '';
          };
        };

        timers.omega-watchdog = {
          description = "External watchdog for omega backup UI";
          wantedBy = [ "timers.target" ];
          timerConfig = {
            OnCalendar = "*-*-* *:00,15,30,45:00";
            Persistent = true;
          };
        };
      };
    };
}
