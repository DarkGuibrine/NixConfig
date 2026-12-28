# Serviços: notificação, idle, calendário, brilho, clima, monitor e hooks.
{ config, ... }:
let
  inherit (config) inventory;
in
{
  flake.modules.homeManager.desktop-noctalia =
    { config, ... }:
    {
      programs.noctalia.settings = {
        osd.background_opacity = config.stylix.opacity.popups;

        notification = {
          enable_daemon = true;
          position = "top_right";
          layer = "overlay";
          background_opacity = 0.88;
          border = true;
          border_color = "outline_variant";
          border_width = 1;
          show_app_name = true;
          show_actions = true;
          show_progress_bar = true;
          group_by_app = true;
          collapse_on_dismiss = true;
          max_visible = 5;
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
            home_nextcloud = {
              type = "caldav";
              name = "OxiCloud";
              provider = "custom";
              server_url = "https://cloud.${inventory.domain}/caldav/";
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
        };

        system.monitor.enabled = true;

        hooks.session_locked = [ "noctalia msg media pause" ];
      };
    };
}
