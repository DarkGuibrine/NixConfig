# Widgets da tela de bloqueio, backdrop e plugins do Noctalia.
{ lib, ... }:
{
  home.desktop-noctalia =
    {
      config,
      hostDesktop,
      hostMonitor,
      ...
    }:
    let
      isUmbriel = hostDesktop == "umbriel";
      isNiri = hostDesktop == "niri";
    in
    {
      programs.noctalia.settings = {
        lockscreen_widgets = {
          enabled = true;
          schema_version = 2;
          widget_order = [
            "lockscreen-login-box@${hostMonitor.name}"
            "lockscreen-clock@${hostMonitor.name}"
          ];
          grid = {
            cell_size = 16;
            major_interval = 4;
            visible = true;
          };
          widget = {
            "lockscreen-clock@${hostMonitor.name}" = {
              type = "clock";
              output = hostMonitor.name;
              box_width = 0.0;
              box_height = 0.0;
              cx = hostMonitor.width / 2.0;
              cy = 300.0;
              placement_width = hostMonitor.width * 1.0;
              placement_height = hostMonitor.height * 1.0;
              rotation = 0.0;
              settings = {
                format = "{:%H:%M}";
                background_opacity = 0.0;
              };
            };
            "lockscreen-login-box@${hostMonitor.name}" = {
              type = "login_box";
              output = hostMonitor.name;
              box_width = 810.0;
              box_height = 196.0;
              cx = hostMonitor.width / 2.0;
              cy = hostMonitor.height - 182.0;
              placement_width = hostMonitor.width * 1.0;
              placement_height = hostMonitor.height * 1.0;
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
                show_session_buttons = true;
                show_unlock_hint = true;
                show_weather = true;
              };
            };
          };
        };

        # O layer-shell `noctalia-backdrop` é exclusivo do overview do Niri;
        # desativá-lo nos demais compositors poupa VRAM e texturas em repouso.
        backdrop = {
          enabled = isNiri;
          blur_intensity = 0.5;
          tint_intensity = 0.3;
        };

        plugins.enabled = [
          "icefish/phone-connect"
          "noctalia/screen_recorder"
          "tadomika_ari/w-engine"
        ]
        ++ lib.optional isUmbriel "noctalia/umbriel-companion";

        plugin_settings = {
          "noctalia/screen_recorder" = {
            audio_codec = "aac";
            audio_source = "both";
            color_range = "full";
            directory = "${config.home.homeDirectory}/Vídeos";
            hide_inactive = true;
            replay_enabled = true;
            video_source = "focused";
          };
          "icefish/phone-connect" = {
            state_update_interval = 30;
            enable_charging_animation = true;
            show_device_name = false;
            battery_display = "hidden";
            language = "en";
            enable_clipboard_action = true;
            panel_placement = "attached";
          };
        };
      };
    };
}
