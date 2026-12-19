# Regras de janela (`window-rule`) e de layer (`layer-rule`) do Niri.
_: {
  flake.modules.homeManager.desktop-niri = {
    wayland.windowManager.niri.settings = {
      window-rule = [
        {
          geometry-corner-radius = [
            1.0
            1.0
            1.0
            1.0
          ];
          clip-to-geometry = true;
          background-effect = {
            blur = true;
            xray = false;
          };
        }
        {
          match._props."app-id"._raw = ''r#"^dev\.noctalia\.Noctalia$"#'';
          open-floating = true;
          default-column-width.fixed = 1080;
          default-window-height.fixed = 920;
        }
        {
          match._props."app-id"._raw = ''r#"^(app\.zen|zen)"#'';
          default-column-width.proportion = 0.5;
        }
        {
          match._props."app-id"._raw = ''r#"^(discord|com\.discord\.libdiscord|discord-phoenix)$"#'';
          default-column-width.proportion = 0.5;
        }
        {
          match._props."app-id"._raw = ''r#"^mpv$"#'';
          variable-refresh-rate = true;
        }
        {
          match._props = {
            "app-id"._raw = ''r#"^steam$"#'';
            title._raw = ''r#"^notificationtoasts_\d+_desktop$"#'';
          };
          default-floating-position._props = {
            x = 10;
            y = 10;
            relative-to = "bottom-right";
          };
        }
        {
          match._props."is-window-cast-target" = true;
          focus-ring = {
            active-color = "#f38ba8";
            inactive-color = "#7d0d2d";
          };
        }
      ];

      layer-rule = [
        {
          match._props.namespace._raw = ''r#"^noctalia-backdrop"#'';
          place-within-backdrop = true;
        }
        {
          match._props.namespace._raw = ''r#"^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd|desktop-widget-[^\"]*)$"#'';
          background-effect.xray = false;
        }
        {
          match._props.namespace._raw = ''r#"^noctalia-window-switcher$"#'';
          background-effect = {
            blur = true;
            xray = false;
          };
        }
      ];
    };
  };
}
