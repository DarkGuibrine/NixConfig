# Relógio e clima declarativos no canto superior direito do desktop.
_: {
  flake.modules.homeManager.desktop-noctalia =
    { osConfig, ... }:
    let
      inherit (osConfig.host.monitor) name width;
      cx = width - 180.0;
    in
    {
      programs.noctalia.settings.desktop_widgets = {
        enabled = true;
        schema_version = 2;
        widget_order = [
          "clock_main"
          "weather_main"
        ];
        grid = {
          visible = true;
          cell_size = 16;
          major_interval = 4;
        };
        widget = {
          clock_main = {
            type = "clock";
            output = name;
            inherit cx;
            cy = 100.0;
            box_width = 0.0;
            box_height = 0.0;
            rotation = 0.0;
            settings = {
              clock_style = "digital";
              format = "{:%H:%M}\n{:%d/%m}";
              center_text = true;
              background = true;
              background_color = "surface";
              background_opacity = 0.75;
              color = "on_surface";
            };
          };
          weather_main = {
            type = "weather";
            output = name;
            inherit cx;
            cy = 200.0;
            box_width = 0.0;
            box_height = 0.0;
            rotation = 0.0;
            settings = {
              background = true;
              background_color = "surface";
              background_opacity = 0.75;
              color = "on_surface";
              show_forecast = false;
            };
          };
        };
      };
    };
}
