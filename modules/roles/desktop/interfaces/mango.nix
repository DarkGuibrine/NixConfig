{ config, lib, ... }:
let
  isMango = config.desktop == "mango";
in
{
  roles.desktop = {
    nixos = lib.mkIf isMango (
      {
        hostMonitor,
        hostUser,
        inputs,
        pkgs,
        ...
      }:
      {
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
              output_name = hostMonitor.name;
            };
          };
        };

        services = {
          displayManager.noctalia-greeter.settings.session.default = "mango";
          greetd.settings.initial_session = {
            command = "mango";
            user = hostUser;
          };
        };
      }
    );

    home = lib.mkIf isMango (
      {
        config,
        hostMonitor,
        inputs,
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
            equibop &
            steam -silent &
          '';

          settings = {
            source_optional = "~/.config/mango/noctalia.conf";

            bind = [
              "ALT,r,reload_config"
              "ALT,q,killclient"
              "SUPER,g,toggleglobal"

              "ALT,T,spawn,kitty"
              "ALT,E,spawn,dolphin"
              "ALT,D,spawn,noctalia msg panel-toggle launcher"
              "ALT,s,spawn,noctalia msg panel-toggle control-center"
              "ALT,comma,spawn,noctalia msg settings-toggle"
              "ALT,v,spawn,noctalia msg panel-toggle clipboard"
              "ALT,n,spawn,noctalia msg notification-dnd-toggle"
              "ALT+SHIFT,T,spawn,noctalia msg theme-mode-toggle"
              "ALT+SHIFT,L,spawn,noctalia msg session lock"
              "ALT,F9,spawn,noctalia msg plugin noctalia/screen_recorder:service all toggle"

              "ALT,Left,focusdir,left"
              "ALT,Right,focusdir,right"
              "ALT,Up,focusdir,up"
              "ALT,Down,focusdir,down"
              "ALT,H,focusdir,left"
              "ALT,L,focusdir,right"
              "ALT,K,focusdir,up"
              "ALT,J,focusdir,down"
              "SUPER,Tab,focusstack,next"
              "SUPER,u,focuslast"

              "ALT+Ctrl,Left,exchange_client,left"
              "ALT+Ctrl,Right,exchange_client,right"
              "ALT+Ctrl,Up,exchange_client,up"
              "ALT+Ctrl,Down,exchange_client,down"
              "ALT+Ctrl,H,exchange_client,left"
              "ALT+Ctrl,L,exchange_client,right"
              "ALT+Ctrl,K,exchange_client,up"
              "ALT+Ctrl,J,exchange_client,down"

              "CTRL+SHIFT,Up,movewin,+0,-50"
              "CTRL+SHIFT,Down,movewin,+0,+50"
              "CTRL+SHIFT,Left,movewin,-50,+0"
              "CTRL+SHIFT,Right,movewin,+50,+0"

              "ALT+Shift,Left,resizewin,-50,+0"
              "ALT+Shift,Right,resizewin,+50,+0"
              "ALT+Shift,Up,resizewin,+0,-50"
              "ALT+Shift,Down,resizewin,+0,+50"
              "SUPER+SHIFT,H,resizewin,-50,+0"
              "SUPER+SHIFT,L,resizewin,+50,+0"
              "SUPER+SHIFT,K,resizewin,+0,-50"
              "SUPER+SHIFT,J,resizewin,+0,+50"

              "ALT,M,togglefullscreen"
              "ALT,F,togglemaximizescreen"
              "ALT,C,set_proportion,1.0"
              "ALT,Tab,toggleoverview,0"
              "ALT,backslash,togglefloating"
              "ALT+SHIFT,f,togglefakefullscreen"
              "SUPER,i,minimized"
              "SUPER,o,toggleoverlay"
              "SUPER+SHIFT,I,restore_minimized"
              "ALT,z,toggle_scratchpad"
              "ALT,x,switch_proportion_preset"

              "ALT+Super+Ctrl,Left,scroller_stack,left"
              "ALT+Super+Ctrl,Right,scroller_stack,right"
              "ALT+Super+Ctrl,Up,scroller_stack,up"
              "ALT+Super+Ctrl,Down,scroller_stack,down"
              "ALT+shift,Return,dwindle_toggle_split_direction"
              "SUPER,e,incnmaster,1"
              "SUPER,t,incnmaster,-1"
              "CTRL+SUPER,2,setlayout,tile"
              "CTRL+SUPER,1,setlayout,scroller"
              "SUPER,n,switch_layout"

              "ALT,1,view,1,0"
              "ALT,2,view,2,0"
              "ALT,3,view,3,0"
              "ALT,4,view,4,0"
              "ALT,5,view,5,0"
              "ALT,6,view,6,0"
              "ALT,7,view,7,0"
              "ALT,8,view,8,0"
              "ALT,9,view,9,0"
              "ALT+Shift,1,tag,1,0"
              "ALT+Shift,2,tag,2,0"
              "ALT+Shift,3,tag,3,0"
              "ALT+Shift,4,tag,4,0"
              "ALT+Shift,5,tag,5,0"
              "ALT+Shift,6,tag,6,0"
              "ALT+Shift,7,tag,7,0"
              "ALT+Shift,8,tag,8,0"
              "ALT+Shift,9,tag,9,0"

              "SUPER+Alt,Left,tagmon,left"
              "SUPER+Alt,Right,tagmon,right"
              "SUPER+Alt,Up,tagmon,up"
              "SUPER+Alt,Down,tagmon,down"

              "ALT+SHIFT,X,incgaps,1"
              "ALT+SHIFT,Z,incgaps,-1"
              "ALT+SHIFT,R,togglegaps"

              "NONE,XF86AudioRaiseVolume,spawn,noctalia msg volume-up"
              "NONE,XF86AudioLowerVolume,spawn,noctalia msg volume-down"
              "NONE,XF86AudioMute,spawn,noctalia msg volume-mute"
              "NONE,XF86AudioMicMute,spawn,noctalia msg mic-mute"
              "NONE,XF86MonBrightnessUp,spawn,noctalia msg brightness-up"
              "NONE,XF86MonBrightnessDown,spawn,noctalia msg brightness-down"

              "NONE,Print,spawn_shell,noctalia msg screenshot-region"
              "SHIFT,Print,spawn_shell,noctalia msg screenshot-fullscreen"
            ];

            blur = 1;
            blur_layer = 0;
            blur_optimized = 1;
            blur_params_radius = 5;
            blur_params_num_passes = 2;
            blur_params_noise = 0.02;
            blur_params_brightness = 0.9;
            blur_params_contrast = 0.9;
            blur_params_saturation = 1.0;

            monitor_rule = "name:${hostMonitor.name},width:${toString hostMonitor.width},height:${toString hostMonitor.height},refresh:${toString hostMonitor.refresh},x:0,y:0,vrr:0";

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

            layer_rule = [
              "animation_type_open:zoom,layer_name:rofi"
              "animation_type_close:zoom,layer_name:rofi"
            ];

            window_rule = [
              "vrr_only_fullscreen:1,title:.*"
              "is_floating:1,width:1020,height:900,app_id:^dev\\.noctalia\\.Noctalia$"
            ];
          };
        };

        home.sessionVariables.QT_QPA_PLATFORMTHEME = lib.mkForce "kde";
      }
    );
  };
}
