# Bloco HUD discreto no canto superior direito: um módulo alinhado por widget.
_: {
  flake.modules.homeManager.desktop-noctalia =
    { osConfig, ... }:
    let
      inherit (osConfig.host.monitor) name width;
      cardWidth = 320.0;
      rightMargin = 32.0;
      cx = width - rightMargin - cardWidth / 2.0;
      card = height: y: {
        output = name;
        inherit cx;
        box_width = cardWidth;
        box_height = height;
        cy = y + height / 2.0;
        rotation = 0.0;
      };
      baseSettings = {
        background = true;
        background_color = "surface_container";
        background_opacity = 0.68;
        background_radius = 10.0;
      };
      textSettings = baseSettings // {
        color = "on_surface";
      };
      mono = {
        font_family = "JetBrainsMono Nerd Font";
      };
    in
    {
      programs.noctalia.settings.desktop_widgets = {
        enabled = true;
        schema_version = 2;
        widget_order = [
          "clock_main"
          "weather_main"
          "calendar_main"
          "media_main"
          "audio_main"
          "sysmon_main"
        ];
        grid = {
          visible = true;
          cell_size = 16;
          major_interval = 4;
        };
        widget = {
          clock_main = card 96.0 32.0 // {
            type = "clock";
            settings =
              textSettings
              // mono
              // {
                clock_style = "digital";
                format = "{:%H:%M}\n{:%d/%m}";
                center_text = true;
                color = "primary";
              };
          };
          weather_main = card 56.0 134.0 // {
            type = "weather";
            settings =
              textSettings
              // mono
              // {
                show_forecast = false;
              };
          };
          calendar_main = card 280.0 196.0 // {
            type = "calendar";
            settings =
              baseSettings
              // mono
              // {
                show_events = false;
                show_week_numbers = false;
              };
          };
          media_main = card 92.0 482.0 // {
            type = "media_player";
            settings = textSettings // {
              layout = "horizontal";
              audio_visualizer = false;
              hide_when_no_media = true;
            };
          };
          audio_main = card 56.0 580.0 // {
            type = "audio_visualizer";
            settings = baseSettings // {
              bands = 24;
              show_wave = true;
              show_when_idle = true;
              color_1 = "primary";
              color_2 = "secondary";
            };
          };
          sysmon_main = card 150.0 642.0 // {
            type = "sysmon";
            settings =
              textSettings
              // mono
              // {
                display = "graph";
                stat = "cpu_usage";
                stat2 = "cpu_temp";
                color = "primary";
                color2 = "secondary";
                show_label = true;
              };
          };
        };
      };
    };
}
