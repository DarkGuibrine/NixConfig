# Widgets da tela de bloqueio e comportamento do lock.
_: {
  flake.modules.homeManager.desktop-noctalia =
    { osConfig, ... }:
    {
      programs.noctalia.settings = {
        # DND enquanto travado; restaura o estado anterior no unlock.
        lockscreen.dnd = true;

        lockscreen_widgets = {
          enabled = true;
          schema_version = 2;
          widget_order = [
            "lockscreen-login-box@${osConfig.host.monitor.name}"
            "lockscreen-clock@${osConfig.host.monitor.name}"
          ];
          grid = {
            cell_size = 16;
            major_interval = 4;
            visible = true;
          };
          widget = {
            "lockscreen-clock@${osConfig.host.monitor.name}" = {
              type = "clock";
              output = osConfig.host.monitor.name;
              box_width = 0.0;
              box_height = 0.0;
              cx = osConfig.host.monitor.width / 2.0;
              cy = 300.0;
              placement_width = osConfig.host.monitor.width * 1.0;
              placement_height = osConfig.host.monitor.height * 1.0;
              rotation = 0.0;
              settings = {
                format = "{:%H:%M}";
                background_opacity = 0.0;
              };
            };
            "lockscreen-login-box@${osConfig.host.monitor.name}" = {
              type = "login_box";
              output = osConfig.host.monitor.name;
              box_width = 810.0;
              box_height = 196.0;
              cx = osConfig.host.monitor.width / 2.0;
              cy = osConfig.host.monitor.height - 182.0;
              placement_width = osConfig.host.monitor.width * 1.0;
              placement_height = osConfig.host.monitor.height * 1.0;
              rotation = 0.0;
              settings = {
                background_color = "surface_container";
                background_opacity = 0.88;
                background_radius = 12.0;
                center_password_text = false;
                input_opacity = 1.0;
                input_radius = 6.0;
                layout = "regular";
                show_caps_lock = true;
                show_keyboard_layout = true;
                show_login_button = true;
                show_media = true;
                show_media_controls = true;
                show_password_reveal = true;
                show_session_buttons = true;
                show_unlock_hint = true;
                show_weather = true;
              };
            };
          };
        };
      };
    };
}
