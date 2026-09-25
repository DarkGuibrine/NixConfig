{ config, lib, ... }:
{
  flake-file.inputs.mangowm.url = "github:mangowm/mango";

  hosts.Alfa.nixos = lib.mkIf (config.desktop == "mango") (
    {
      inputs,
      lib,
      pkgs,
      ...
    }:
    {
      programs.mango = {
        enable = true;
      };

      environment.systemPackages = with pkgs; [
        slurp
      ];

      services.displayManager.noctalia-greeter = {
        enable = true;
        settings = {
          session.default = "mango";
          keyboard.layout = "us";
        };
      };

      xdg.portal = {
        config.mango = {
          "org.freedesktop.impl.portal.Secret" = lib.mkForce [ "gnome-keyring" ];
          "org.freedesktop.impl.portal.ScreenCast" = lib.mkForce [ "wlr" ];
          "org.freedesktop.impl.portal.Screenshot" = lib.mkForce [ "wlr" ];
          "org.freedesktop.impl.portal.Inhibit" = lib.mkForce [ ];
        };
      };

      xdg.portal.wlr = {
        enable = true;
        settings.screencast = {
          chooser_type = "none";
          output_name = "DP-1";
        };
      };

      services.greetd = {
        settings = {
          initial_session = {
            command = "mango";
            user = "gui";
          };
        };
      };

      imports = [
        inputs.mangowm.nixosModules.mango
        inputs.noctalia-greeter.nixosModules.default
      ];
    }
  );

  hosts.Alfa.home = lib.mkIf (config.desktop == "mango") (
    {
      inputs,
      lib,
      pkgs,
      ...
    }:
    {
      imports = [
        inputs.mangowm.hmModules.mango
      ];

      wayland.windowManager.mango = {
        enable = true;
        package = inputs.mangowm.packages.${pkgs.stdenv.hostPlatform.system}.mango;

        autostart_sh = ''
          zen-beta &
          equibop &
          sunshine &
          steam -silent &
        '';

        settings = {
          bind = [
            "ALT,r,reload_config"
            "ALT,q,killclient"
            "SUPER,g,toggleglobal"

            "ALT,T,spawn,kitty"
            "ALT,E,spawn,dolphin"
            "ALT,D,spawn,noctalia msg panel-toggle launcher"
            "ALT,s,spawn,noctalia msg panel-toggle control-center"
            "ALT,v,spawn,noctalia msg panel-toggle clipboard"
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
            "ALT+Shift,H,resizewin,-50,+0"
            "ALT+Shift,L,resizewin,+50,+0"
            "ALT+Shift,K,resizewin,+0,-50"
            "ALT+Shift,J,resizewin,+0,+50"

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
            "NONE,XF86MonBrightnessUp,spawn,noctalia msg brightness-up"
            "NONE,XF86MonBrightnessDown,spawn,noctalia msg brightness-down"
            "CTRL+ALT,backslash,spawn,swaync-client -t"
            "CTRL+ALT,BackSpace,spawn,swaync-client -C"

            "none,Print,spawn_shell,noctalia msg screenshot-region"
            "CTRL+ALT,a,spawn_shell,grim -g \"$(slurp -b '#2E2A1E55' -c '#fb751bff')\" -t ppm - | satty -f -"
            "SUPER,h,spawn,bash ~/.config/mango/scripts/hide_waybar_mango.sh"
            "SUPER,l,spawn,swaylock -f -c 000000"
            "SUPER,p,spawn,bash ~/.config/mango/scripts/monitor.sh"
            "SUPER+SHIFT,p,spawn,bash ~/.config/mango/scripts/virmon.sh"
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

          monitorrule = "name:DP-1,width:1920,height:1080,refresh:144,x:0,y:0,vrr:0";

          cursor_size = 24;
          cursor_theme = "Bibata-Modern-Classic";

          shadows = 1;
          layer_shadows = 0;
          shadow_only_floating = 0;
          shadows_size = 4;
          shadows_blur = 12;
          shadows_position_x = 2;
          shadows_position_y = 2;
          shadowscolor = "0x000000ff";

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
          fadein_begin_opacity = 0.5;
          fadeout_begin_opacity = 0.8;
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
          animation_curve_opafadeout = "0.5,0.5,0.5,0.5";
          animation_curve_opafadein = "0.46,1.0,0.29,1";

          scroller_structs = 0;
          scroller_default_proportion = 0.5;
          scroller_focus_center = 0;
          scroller_prefer_center = 0;
          edge_scroller_pointer_focus = 0;
          edge_scroller_focus_allow_speed = 0.0;
          scroller_default_proportion_single = 1.0;
          scroller_proportion_preset = "0.5,0.8,1.0";

          new_is_master = 1;
          default_mfact = 0.55;
          default_nmaster = 1;
          smartgaps = 0;

          dwindle_smart_split = 0;
          dwindle_drop_simple_split = 1;
          dwindle_manual_split = 0;
          dwindle_hsplit = 1;
          dwindle_vsplit = 1;
          dwindle_preserve_split = 0;

          hotarea_size = 10;
          enable_hotarea = 0;
          ov_tab_mode = 1;
          overviewgappi = 5;
          overviewgappo = 30;

          no_border_when_single = 0;
          axis_bind_apply_timeout = 100;
          focus_on_activate = 1;
          idleinhibit_ignore_visible = 0;
          sloppyfocus = 0;
          warpcursor = 0;
          focus_cross_monitor = 0;
          focus_cross_tag = 0;
          enable_floating_snap = 0;
          snap_distance = 30;
          drag_tile_to_tile = 1;
          drag_tile_small = 1;

          repeat_rate = 25;
          repeat_delay = 600;
          numlockon = 0;
          xkb_rules_layout = "us";
          xkb_rules_variant = "intl";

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

          gappih = 0;
          gappiv = 0;
          gappoh = 1;
          gappov = 1;
          scratchpad_width_ratio = 0.8;
          scratchpad_height_ratio = 0.9;
          borderpx = 4;

          tagrule = [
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

          layerrule = [
            "animation_type_open:zoom,layer_name:rofi"
            "animation_type_close:zoom,layer_name:rofi"
          ];

          windowrule = [
            "vrr_only_fullscreen:1,title:.*"
          ];
        };
      };

      services.gnome-keyring = {
        enable = true;
        components = [
          "pkcs11"
          "secrets"
          "ssh"
        ];
      };

      xdg.portal = {
        enable = true;
        config.mango = {
          "default" = [
            "gtk"
            "kde"
          ];
          "org.freedesktop.impl.portal.FileChooser" = "kde";
          "org.freedesktop.impl.portal.Inhibit" = "none";
          "org.freedesktop.impl.portal.ScreenCast" = "wlr";
          "org.freedesktop.impl.portal.Screenshot" = "wlr";
        };
        extraPortals = with pkgs; [
          kdePackages.xdg-desktop-portal-kde
          xdg-desktop-portal-gtk
          xdg-desktop-portal-wlr
        ];
      };

      home.sessionVariables = {
        QT_QPA_PLATFORMTHEME = lib.mkForce "kde";
      };
    }
  );
}
