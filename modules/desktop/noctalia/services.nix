# Serviços do Noctalia: notificações, OSD, idle, calendário, brilho, clima,
# localização, monitor de sistema, control center e hooks.
_: {
  home.desktop-noctalia = _: {
    programs.noctalia.settings = {
      notification = {
        position = "top_right";
        layer = "top";
        border = true;
        collapse_on_dismiss = true;
        max_visible = 6;
        enable_daemon = true;
        keep_dismissed_in_history = true;
        # Histórico cifrado cresce sem limite por padrão (0); 720 h = 30 dias.
        history_retention_hours = 720;
      };

      idle = {
        pre_action_fade_seconds = 2.0;
        behavior_order = [
          "lock"
          "screen-off"
        ];
        behavior = {
          lock = {
            timeout = 600;
            action = "lock";
            enabled = false;
          };
          screen-off = {
            timeout = 660;
            action = "screen_off";
            enabled = false;
          };
        };
      };

      brightness = {
        enable_ddcutil = true;
        sync_all_monitors = true;
      };

      calendar = {
        enabled = true;
        dedupe_events = true;
        account = {
          personal_google.type = "google";
        };
      };

      location = {
        address = "Riachao Do Jacuipe, Brasil";
        latitude = -11.81;
        longitude = -39.39;
      };

      nightlight = {
        enabled = false;
        temperature_day = 6500;
        temperature_night = 4000;
      };

      weather = {
        enabled = true;
        refresh_minutes = 30;
        unit = "metric";
      };

      control_center = {
        sidebar = "compact";
        hidden_tabs = [ "screen-time" ];
      };

      system.monitor.enabled = true;

      hooks.session_locked = [ "noctalia msg media pause" ];
    };
  };
}
