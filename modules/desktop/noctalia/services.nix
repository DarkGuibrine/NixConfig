# Serviços: notificação, idle, calendário, brilho, clima, monitor e hooks.
_: {
  flake.modules.homeManager.desktop-noctalia = _: {
    programs.noctalia.settings = {
      notification = {
        position = "top_right";
        layer = "top";
        border = true;
        collapse_on_dismiss = true;
        max_visible = 6;
        enable_daemon = true;
        keep_dismissed_in_history = true;
        # 720 h = 30 dias de histórico cifrado.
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
            enabled = true;
          };
          screen-off = {
            timeout = 660;
            action = "screen_off";
            enabled = true;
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
          home_nextcloud = {
            type = "caldav";
            name = "OxiCloud";
            provider = "custom";
            server_url = "https://cloud.darkgui.com.br/caldav/";
            username = "admin";
            calendars = [ ];
          };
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
        shortcuts = [
          { type = "audio"; }
          { type = "mic_mute"; }
          { type = "dark_mode"; }
          { type = "screen_recorder"; }
          { type = "clipboard"; }
          { type = "system"; }
        ];
      };

      osd = {
        position = "top_right";
        orientation = "vertical";
        position_vertical = "center_right";
      };

      system.monitor.enabled = true;

      hooks.session_locked = [ "noctalia msg media pause" ];
    };
  };
}
