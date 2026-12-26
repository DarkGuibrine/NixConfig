{ inputs, ... }:
{
  flake.modules.nixos.desktop-umbriel = _: {
    services.greetd.settings.initial_session.command = "start-umbriel";

    imports = [ inputs.umbriel.nixosModules.default ];

    programs.umbriel.enable = true;

    xdg.portal.config.umbriel."org.freedesktop.impl.portal.FileChooser" = [
      "luciole"
      "gtk"
    ];

    services.displayManager.noctalia-greeter.settings.session.default = "umbriel";
  };
  flake.modules.homeManager.desktop-umbriel =
    { osConfig, config, ... }:
    {
      imports = [ inputs.umbriel.homeModules.default ];

      # Ordena o Noctalia depois do compositor ficar pronto (e encerra junto).
      wayland.systemd.target = "umbriel-session.target";

      programs.umbriel = {
        enable = true;
        settings = {
          # `noctalia.toml` é escrito pelo template; `files` só habilita o preset.
          include = {
            optional.files = [ "noctalia.toml" ];
            files = [
              "/run/current-system/sw/share/umbriel/effects/border/pulse/effect.toml"
              "/run/current-system/sw/share/umbriel/effects/border/audio/effect.toml"
              "/run/current-system/sw/share/umbriel/effects/backdrop/liquid-glass/effect.toml"
            ];
          };

          general = {
            autostart = [ ];
            mod_key = "Alt";
            xwayland = true;
            xwayland_native_resolution = true;
            xwayland_primary_output = osConfig.host.monitor.name;
            show_cheatsheet = false;
            focus_on_activate = false;
            honor_restored_maximize = true;
          };

          scratchpad = [
            {
              name = "terminal";
              spawn_when_empty = "kitty --class scratchpad-terminal";
              hide_when_empty = true;
            }
            {
              name = "music";
              spawn_when_empty = "kitty --class scratchpad-music";
              hide_when_empty = true;
            }
          ];

          effects = {
            max_fps = osConfig.host.monitor.refresh;
            in_capture = false;
            # Presets: border pulse|audio · animation reveal|squash|workspace_wipe · "" desliga.
            border = "pulse";
            border_unfocused = false;
          };

          workspaces = {
            back_and_forth = false;
            empty_above = false;
          };

          appearance = {
            prefer_no_csd = true;
            border_width = 2;
            outer_border_width = 0;
            corner_radius = 5;
            drag_opacity = 0.75;

            blur = {
              enabled = true;
              optimized = true;
              passes = 3;
              radius = 5;
              noise = 0.02;
              brightness = 0.9;
              contrast = 0.9;
              saturation = 1.1;
            };

            shadow = {
              enabled = true;
              softness = 10;
              offset_x = 2;
              offset_y = 2;
            };
          };

          overview = {
            zoom = 0.5;
            background_blur = true;
            workspace_wallpaper = true;
            shortcuts = true;
            shortcut_keys = "1234567890";
          };

          animation = {
            enabled = true;
            duration_ms = 250;
            curve = "easeout";

            windows_in = {
              duration_ms = 200;
              style = "popin";
              scale = 0.9;
            };
            windows_out = {
              duration_ms = 150;
              style = "fade";
            };
            windows_move.curve = "snappy";
            workspaces = {
              enabled = true;
              duration_ms = 250;
              curve = "easeout";
            };
            overview = {
              enabled = true;
              duration_ms = 300;
              curve = "easeout";
            };
            scratchpad = {
              enabled = true;
              dim = 0.5;
              blur = true;
            };
            border = {
              enabled = true;
              duration_ms = 200;
            };
            dim_unfocused = {
              enabled = true;
              dim = 0.25;
            };
            # Desligado: o Noctalia já anima as próprias superfícies.
            layers.enabled = false;
          };

          hot_corners = {
            top_left = {
              enabled = true;
              delay_ms = 500;
              action = "overview-open";
            };
            bottom_right = {
              enabled = true;
              delay_ms = 500;
              action = "spawn noctalia msg panel-toggle launcher";
            };
          };

          layout = {
            mode = "scrolling";
            gap = 3;
            extent_presets = [
              0.333
              0.5
              0.667
            ];
            scrolling = {
              default_extent_fraction = 0.5;
              center_underfull_strip = true;
              center_focused = "on_overflow";
              center_on_overview_select = true;
            };
          };

          output.${osConfig.host.monitor.name} = {
            inherit (osConfig.host.monitor) mode;
            scale = 1.0;
            focus_at_startup = true;
            vrr = "fullscreen";
            tearing = true;
            hdr = "auto";
            color_profile = "edid";
            direct_scanout = true;
            bit_depth = 10;
            sdr_white = 203;
            workspaces = "dynamic";
            min_workspaces = 5;
          };

          input = {
            middle_click_paste = false;
            keyboard = {
              layout = "us";
              variant = "altgr-intl";
              repeat_rate = 30;
              repeat_delay = 500;
              numlock_toggle = true;
            };
            touchpad = {
              tap = true;
              natural_scroll = true;
              # Touchpad desligado enquanto há mouse externo conectado.
              disable_on_external_mouse = true;
            };
            mouse = {
              accel_profile = "flat";
              sensitivity = 0.0;
            };
            cursor = {
              theme = config.stylix.cursor.name;
              size = config.stylix.cursor.size;
              hardware_cursor = true;
              hide_when_typing = false;
              follows_focus = false;
            };
            focus.follows_mouse = "off";
            mod_right_double_click = "maximize";
            drag_edge_scroll = {
              enabled = true;
              trigger_zone = 40;
              delay_ms = 100;
              max_speed = 2000.0;
            };
            # `[[input.device]]` é plano: sem subtabelas mouse/keyboard e sem numlock_toggle.
            device = [
              {
                name = "Attack Shark X11";
                accel_profile = "flat";
                sensitivity = 0.0;
                natural_scroll = false;
              }
              {
                name = "Akko F75";
                layout = "us";
                variant = "altgr-intl";
                repeat_rate = 35;
                repeat_delay = 450;
              }
              {
                name = "AT Translated Set 2 keyboard";
                layout = "us";
                variant = "altgr-intl";
                repeat_rate = 30;
                repeat_delay = 500;
              }
            ];
          };
        };
      };
    };
}
