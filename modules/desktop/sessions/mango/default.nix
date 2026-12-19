{ inputs, lib, ... }:
{
  flake.modules.nixos.desktop-mango =
    { config, pkgs, ... }:
    {
      services.greetd.settings.initial_session.command = "mango";

      imports = [ inputs.mangowm.nixosModules.mango ];

      programs.mango.enable = true;

      environment.systemPackages = with pkgs; [ slurp ];

      xdg.portal = {
        enable = true;
        config.mango = {
          default = lib.mkForce [
            "gtk"
            "kde"
          ];
          "org.freedesktop.impl.portal.FileChooser" = "kde";
        };
        extraPortals = [ pkgs.kdePackages.xdg-desktop-portal-kde ];
        wlr = {
          enable = true;
          settings.screencast = {
            chooser_type = "none";
            output_name = config.host.monitor.name;
          };
        };
      };

      services.displayManager.noctalia-greeter.settings.session.default = "mango";
    };
  flake.modules.homeManager.desktop-mango =
    {
      osConfig,
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (config.lib.stylix) colors;
    in
    {
      imports = [ inputs.mangowm.hmModules.mango ];

      wayland.windowManager.mango = {
        enable = true;
        package = inputs.mangowm.packages.${pkgs.stdenv.hostPlatform.system}.mango;

        # Coloca `source_optional` no final de `config.conf` para que as cores
        # dinâmicas geradas pelo Noctalia em `noctalia.conf` sobreponham o fallback.
        bottomPrefixes = [ "source" ];

        autostart_sh = ''
          zen-beta &
          discord-phoenix &
          steam -silent &
        '';

        settings = {
          source_optional = "~/.config/mango/noctalia.conf";

          blur = 1;
          blur_layer = 0;
          blur_optimized = 1;
          blur_params_radius = 5;
          blur_params_num_passes = 2;
          blur_params_noise = 0.02;
          blur_params_brightness = 0.9;
          blur_params_contrast = 0.9;
          blur_params_saturation = 1.0;

          monitor_rule = "name:${osConfig.host.monitor.name},width:${toString osConfig.host.monitor.width},height:${toString osConfig.host.monitor.height},refresh:${toString osConfig.host.monitor.refresh},x:0,y:0,vrr:0";

          cursor_size = config.stylix.cursor.size;
          cursor_theme = config.stylix.cursor.name;

          shadows = 1;
          layer_shadows = 1;
          shadow_only_floating = 0;
          shadows_size = 4;
          shadows_blur = 12;
          shadows_position_x = 2;
          shadows_position_y = 2;
          shadows_color = "0x000000ff";

          border_radius = 6;
          no_radius_when_single = 0;
          focused_opacity = 1.0;
          unfocused_opacity = 1.0;

          animations = 1;
          layer_animations = 0;
          animation_type_open = "slide";
          animation_type_close = "slide";
          animation_fade_in = 1;
          animation_fade_out = 1;
          tag_animation_direction = 1;
          zoom_initial_ratio = 0.4;
          zoom_end_ratio = 0.8;
          fade_in_begin_opacity = 0.5;
          fade_out_begin_opacity = 0.8;
          animation_duration_move = 500;
          animation_duration_open = 400;
          animation_duration_tag = 350;
          animation_duration_close = 800;
          animation_duration_focus = 0;
          animation_curve_open = "0.46,1.0,0.29,1";
          animation_curve_move = "0.46,1.0,0.29,1";
          animation_curve_tag = "0.46,1.0,0.29,1";
          animation_curve_close = "0.08,0.92,0,1";
          animation_curve_focus = "0.46,1.0,0.29,1";
          animation_curve_opacity_fade_out = "0.5,0.5,0.5,0.5";
          animation_curve_opacity_fade_in = "0.46,1.0,0.29,1";

          scroller_structs = 0;
          scroller_default_proportion = 0.5;
          scroller_focus_center = 0;
          scroller_prefer_center = 0;
          edge_scroller_pointer_focus = 0;
          edge_scroller_focus_allow_speed = 0.0;
          scroller_default_proportion_single = 1.0;
          scroller_proportion_preset = "0.5,0.8,1.0";

          new_is_master = 1;
          default_master_factor = 0.55;
          default_master_count = 1;
          smart_gaps = 0;

          dwindle_smart_split = 0;
          dwindle_drop_simple_split = 1;
          dwindle_manual_split = 0;
          dwindle_horizontal_split = 1;
          dwindle_vertical_split = 1;
          dwindle_preserve_split = 0;

          monocle_tab_mode = 1;
          deck_tab_mode = 1;

          hotarea_size = 10;
          enable_hotarea = 0;
          overview_gap_inner = 5;
          overview_gap_outer = 30;

          no_border_when_single = 0;
          axis_bind_apply_timeout = 100;
          focus_on_activate = 1;
          idle_inhibit_ignore_visible = 0;
          sloppy_focus = 0;
          warp_cursor = 0;
          focus_cross_monitor = 0;
          focus_cross_tag = 0;
          enable_floating_snap = 0;
          snap_distance = 30;
          drag_tile_to_tile = 1;
          drag_tile_small = 1;

          repeat_rate = 25;
          repeat_delay = 600;
          numlock_on = 1;
          xkb_rules_layout = "us";
          xkb_rules_variant = "altgr-intl";

          disable_trackpad = 0;
          tap_to_click = 1;
          tap_and_drag = 1;
          drag_lock = 1;
          trackpad_natural_scrolling = 0;
          trackpad_disable_while_typing = 1;
          trackpad_left_handed = 0;
          trackpad_middle_button_emulation = 0;
          swipe_min_threshold = 1;

          mouse_natural_scrolling = 0;
          mouse_accel_profile = 0;

          gap_inner_horizontal = 0;
          gap_inner_vertical = 0;
          gap_outer_horizontal = 1;
          gap_outer_vertical = 1;
          scratchpad_width_ratio = 0.8;
          scratchpad_height_ratio = 0.9;
          border_px = 4;

          root_color = "0x${colors.base00}ff";
          border_color = "0x${colors.base03}ff";
          focus_color = "0x${colors.base0D}ff";
          urgent_color = "0x${colors.base08}ff";

          tag_rule = [
            "id:1,layout_name:scroller"
            "id:2,layout_name:scroller"
            "id:3,layout_name:scroller"
            "id:4,layout_name:scroller"
            "id:5,layout_name:scroller"
            "id:6,layout_name:scroller"
            "id:7,layout_name:scroller"
            "id:8,layout_name:scroller"
            "id:9,layout_name:scroller"
          ];

          window_rule = [
            "vrr_only_fullscreen:1,title:.*"
            "is_floating:1,width:1020,height:900,app_id:^dev\\.noctalia\\.Noctalia$"
          ];
        };
      };

      home.sessionVariables.QT_QPA_PLATFORMTHEME = lib.mkForce "kde";
    };
}
