_: {
  flake.modules.nixos.desktop-hyprland =
    { pkgs, ... }:
    {
      services.greetd.settings.initial_session.command = "uwsm start hyprland";

      programs.hyprland = {
        enable = true;
        package = pkgs.hyprland;
        withUWSM = true;
        xwayland.enable = true;
      };

      xdg.portal = {
        extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
        config = {
          common."org.freedesktop.impl.portal.FileChooser" = [
            "luciole"
            "gtk"
          ];
          hyprland."org.freedesktop.impl.portal.ScreenCast" = "hyprland";
        };
      };

      services.displayManager.noctalia-greeter.settings.session.default = "hyprland";
    };
  flake.modules.homeManager.desktop-hyprland =
    {
      osConfig,
      config,
      pkgs,
      ...
    }:
    {
      home.sessionVariables = {
        HYPRCURSOR_THEME = config.stylix.cursor.name;
        HYPRCURSOR_SIZE = toString config.stylix.cursor.size;
      };

      xdg.configFile."uwsm/env".source =
        "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh";

      wayland.windowManager.hyprland = {
        enable = true;
        package = pkgs.hyprland;
        configType = "lua";
        systemd.enable = false;
        xwayland.enable = true;
        settings = {
          config = {
            general = {
              layout = "scrolling";
              gaps_in = 3;
              gaps_out = 3;
              border_size = 2;
              allow_tearing = true;
            };
            scrolling = {
              column_width = 0.5;
              explicit_column_widths = "0.333, 0.5, 0.667, 1.0";
              focus_fit_method = 1;
              follow_focus = true;
              follow_min_visible = 0.4;
              fullscreen_on_one_column = true;
              wrap_focus = false;
              wrap_swapcol = true;
            };
            decoration = {
              rounding = 5;
              active_opacity = 1.0;
              inactive_opacity = 1.0;
              blur = {
                enabled = true;
                size = 5;
                passes = 3;
                noise = 0.02;
                brightness = 0.9;
                contrast = 0.9;
                vibrancy = 0.1;
              };
              shadow = {
                enabled = true;
                range = 10;
                offset = "2 2";
              };
            };
            animations.enabled = true;
            input = {
              kb_layout = "us";
              kb_variant = "altgr-intl";
              repeat_rate = 25;
              repeat_delay = 600;
              numlock_by_default = true;
              follow_mouse = 0;
              accel_profile = "flat";
              sensitivity = 0.0;
              touchpad = {
                tap_to_click = true;
                natural_scroll = true;
              };
            };
            misc = {
              middle_click_paste = false;
              focus_on_activate = false;
              disable_hyprland_logo = true;
            };
          };

          monitor = [
            {
              output = osConfig.host.monitor.name;
              inherit (osConfig.host.monitor) mode;
              position = "auto";
              scale = "1";
              vrr = 2;
            }
          ];
        };
      };
      stylix.targets.hyprland.enable = true;
    };
}
