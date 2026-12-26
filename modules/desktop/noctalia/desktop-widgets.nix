# Painel informativo à direita: relógio, clima, calendário, mídia e sysmon.
_: {
  flake.modules.homeManager.desktop-noctalia =
    { osConfig, ... }:
    let
      inherit (osConfig.host.monitor) name width;
      cx = width - 200.0;
      card = {
        output = name;
        inherit cx;
        box_width = 320.0;
        box_height = 0.0;
        rotation = 0.0;
      };
      cardSettings = {
        background = true;
        background_color = "surface";
        background_opacity = 0.65;
        background_radius = 12.0;
      };
      textSettings = cardSettings // {
        color = "on_surface";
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
          "sysmon_main"
        ];
        grid = {
          visible = true;
          cell_size = 16;
          major_interval = 4;
        };
        widget = {
          clock_main = card // {
            type = "clock";
            cy = 90.0;
            settings = textSettings // {
              clock_style = "digital";
              format = "{:%H:%M}\n{:%d/%m}";
              center_text = true;
            };
          };
          weather_main = card // {
            type = "weather";
            cy = 195.0;
            settings = textSettings // {
              show_forecast = false;
            };
          };
          calendar_main = card // {
            type = "calendar";
            cy = 440.0;
            settings = cardSettings // {
              show_events = true;
              show_week_numbers = false;
              show_events_location = false;
            };
          };
          media_main = card // {
            type = "media_player";
            cy = 710.0;
            settings = textSettings // {
              layout = "horizontal";
              audio_visualizer = true;
              hide_when_no_media = true;
            };
          };
          sysmon_main = card // {
            type = "sysmon";
            cy = 900.0;
            settings = textSettings // {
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
