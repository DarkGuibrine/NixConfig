{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
{
  imports = [
    # Import mango home-manager module (hmModules.mango binds the flake `self`)
    inputs.mangowm.hmModules.mango
    # Noctalia home-manager module (defines the programs.noctalia option)
    inputs.noctalia.homeModules.default
    # Import noctalia config (bar, theme, mango template) so it applies on the mango desktop
    ./noctalia.nix
  ];

  wayland.windowManager.mango = {
    enable = true;
    package = inputs.mangowm.packages.${pkgs.stdenv.hostPlatform.system}.mango;

    # Autostart apps (from auto_start.conf)
    # Note: noctalia não inicia aqui — usa o serviço systemd do próprio Noctalia
    # (programs.noctalia.systemd.enable), que dá auto-restart.
    autostart_sh = ''
      zen-beta &
      equibop &
      sunshine &
      steam -silent &
    '';

    # Structured settings (from config.conf + binds.conf + windowrule.conf)
    settings = {
      # Cores são geradas pelo target do Stylix (stylix.targets.mango),
      # que injeta diretamente em wayland.windowManager.mango.settings.


      # Keybinds (bind) - organizados por seção
      bind = [
        # ── Sistema ──────────────────────────────────────────────
        "ALT,r,reload_config"
        "ALT,q,killclient"
        "SUPER,g,toggleglobal"

        # ── Apps ────────────────────────────────────────────────
        "ALT,T,spawn,kitty"
        "ALT,E,spawn,dolphin"
        "ALT,D,spawn,noctalia msg panel-toggle launcher"
        "ALT,s,spawn,noctalia msg panel-toggle control-center"
        "ALT,v,spawn,noctalia msg panel-toggle clipboard"
        "ALT,F9,spawn,noctalia msg plugin noctalia/screen_recorder:service all toggle"

        # ── Foco ────────────────────────────────────────────────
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

        # ── Trocar posição (exchange_client) ────────────────────
        "ALT+Ctrl,Left,exchange_client,left"
        "ALT+Ctrl,Right,exchange_client,right"
        "ALT+Ctrl,Up,exchange_client,up"
        "ALT+Ctrl,Down,exchange_client,down"
        "ALT+Ctrl,H,exchange_client,left"
        "ALT+Ctrl,L,exchange_client,right"
        "ALT+Ctrl,K,exchange_client,up"
        "ALT+Ctrl,J,exchange_client,down"

        # ── Mover janela livre (movewin) ────────────────────────
        "CTRL+SHIFT,Up,movewin,+0,-50"
        "CTRL+SHIFT,Down,movewin,+0,+50"
        "CTRL+SHIFT,Left,movewin,-50,+0"
        "CTRL+SHIFT,Right,movewin,+50,+0"

        # ── Redimensionar (resizewin) ───────────────────────────
        "ALT+Shift,Left,resizewin,-50,+0"
        "ALT+Shift,Right,resizewin,+50,+0"
        "ALT+Shift,Up,resizewin,+0,-50"
        "ALT+Shift,Down,resizewin,+0,+50"
        "ALT+Shift,H,resizewin,-50,+0"
        "ALT+Shift,L,resizewin,+50,+0"
        "ALT+Shift,K,resizewin,+0,-50"
        "ALT+Shift,J,resizewin,+0,+50"

        # ── Estado da janela ────────────────────────────────────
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

        # ── Layout (scroller / dwindle / tile) ──────────────────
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

        # ── Tags (view / tag) ───────────────────────────────────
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

        # ── Monitores ───────────────────────────────────────────
        "SUPER+Alt,Left,tagmon,left"
        "SUPER+Alt,Right,tagmon,right"
        "SUPER+Alt,Up,tagmon,up"
        "SUPER+Alt,Down,tagmon,down"

        # ── Gaps ────────────────────────────────────────────────
        "ALT+SHIFT,X,incgaps,1"
        "ALT+SHIFT,Z,incgaps,-1"
        "ALT+SHIFT,R,togglegaps"

        # ── Áudio, brilho & notificações ────────────────────────
        "NONE,XF86AudioRaiseVolume,spawn,noctalia msg volume-up"
        "NONE,XF86AudioLowerVolume,spawn,noctalia msg volume-down"
        "NONE,XF86AudioMute,spawn,noctalia msg volume-mute"
        "NONE,XF86MonBrightnessUp,spawn,noctalia msg brightness-up"
        "NONE,XF86MonBrightnessDown,spawn,noctalia msg brightness-down"
        "CTRL+ALT,backslash,spawn,swaync-client -t"
        "CTRL+ALT,BackSpace,spawn,swaync-client -C"

        # ── Screenshot & utilitários ────────────────────────────
        "none,Print,spawn_shell,noctalia msg screenshot-region"
        "CTRL+ALT,a,spawn_shell,grim -g \"$(slurp -b '#2E2A1E55' -c '#fb751bff')\" -t ppm - | satty -f -"
        "SUPER,h,spawn,bash ~/.config/mango/scripts/hide_waybar_mango.sh"
        "SUPER,l,spawn,swaylock -f -c 000000"
        "SUPER,p,spawn,bash ~/.config/mango/scripts/monitor.sh"
        "SUPER+SHIFT,p,spawn,bash ~/.config/mango/scripts/virmon.sh"
      ];

      # Window effects (Noctalia docs: blur em janelas, sem blur nas layers)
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

      # Animations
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

      # Scroller Layout
      scroller_structs = 0;
      scroller_default_proportion = 0.5;
      scroller_focus_center = 0;
      scroller_prefer_center = 0;
      edge_scroller_pointer_focus = 0;
      edge_scroller_focus_allow_speed = 0.0;
      scroller_default_proportion_single = 1.0;
      scroller_proportion_preset = "0.5,0.8,1.0";

      # Master-Stack Layout
      new_is_master = 1;
      default_mfact = 0.55;
      default_nmaster = 1;
      smartgaps = 0;

      # Dwindle Layout
      dwindle_smart_split = 0;
      dwindle_drop_simple_split = 1;
      dwindle_manual_split = 0;
      dwindle_hsplit = 1;
      dwindle_vsplit = 1;
      dwindle_preserve_split = 0;

      # Overview
      hotarea_size = 10;
      enable_hotarea = 0;
      ov_tab_mode = 1;
      overviewgappi = 5;
      overviewgappo = 30;

      # Misc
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

      # Keyboard
      repeat_rate = 25;
      repeat_delay = 600;
      numlockon = 0;
      xkb_rules_layout = "us";
      xkb_rules_variant = "intl";

      # Trackpad
      disable_trackpad = 0;
      tap_to_click = 1;
      tap_and_drag = 1;
      drag_lock = 1;
      trackpad_natural_scrolling = 0;
      trackpad_disable_while_typing = 1;
      trackpad_left_handed = 0;
      trackpad_middle_button_emulation = 0;
      swipe_min_threshold = 1;

      # Mouse
      mouse_natural_scrolling = 0;
      mouse_accel_profile = 0;

      # Appearance
      gappih = 0;
      gappiv = 0;
      gappoh = 1;
      gappov = 1;
      scratchpad_width_ratio = 0.8;
      scratchpad_height_ratio = 0.9;
      borderpx = 4;

      # Layout rules (tagrule)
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

      # Layer rules
      layerrule = [
        "animation_type_open:zoom,layer_name:rofi"
        "animation_type_close:zoom,layer_name:rofi"
      ];

      # Window rules (from windowrule.conf)
      windowrule = [
        "vrr_only_fullscreen:1,title:.*"
      ];
    };

  };

  # GNOME Keyring: a sessão mango aponta o portal Secret para gnome-keyring,
  # então é preciso iniciar o daemon aqui (senão apps reclamam "sem secret service").
  services.gnome-keyring = {
    enable = true;
    components = [ "pkcs11" "secrets" "ssh" ];
  };

  # Portals (same as before)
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

  # ── Qt/KDE theming (mesmo fix do niri) ─────────────────────────────────
  # Gera o color scheme KDE do Stylix (kdeglobals) p/ apps KDE como Dolphin.
  stylix.targets.kde.enable = true;

  # Tema/cores do próprio Mango (borders, grupos, jump labels...) via Stylix.
  stylix.targets.mango.enable = true;

  # Garante que a sessão mango use o platform theme KDE (e não o qt5ct do
  # stylix.targets.qt), para o Dolphin ler o kdeglobals/color-schemes.
  home.sessionVariables = {
    QT_QPA_PLATFORMTHEME = lib.mkForce "kde";
  };

  # O Stylix coloca o color scheme no profile, mas o Dolphin (via XDG_DATA_DIRS
  # da sessão mango) nem sempre o encontra. Grava em ~/.local/share/color-schemes
  # que é o local XDG padrão que apps KDE sempre buscam.
  xdg.dataFile."color-schemes/TokyoNight.colors".text = ''
    [ColorEffects:Disabled]
    ColorAmount=0
    ColorEffect=0
    ContrastAmount=0.500000
    ContrastEffect=1
    IntensityAmount=0
    IntensityEffect=0
    [ColorEffects:Inactive]
    ColorAmount=0
    ColorEffect=0
    ContrastAmount=0.500000
    ContrastEffect=1
    IntensityAmount=0
    IntensityEffect=0
    [Colors:Button]
    BackgroundAlternate=22,22,30
    BackgroundNormal=26,27,38
    DecorationFocus=122,162,247
    DecorationHover=122,162,247
    ForegroundActive=169,177,214
    ForegroundInactive=169,177,214
    ForegroundLink=169,177,214
    ForegroundNegative=247,118,142
    ForegroundNeutral=122,162,247
    ForegroundNormal=169,177,214
    ForegroundPositive=158,206,106
    ForegroundVisited=169,177,214
    [Colors:Complementary]
    BackgroundAlternate=22,22,30
    BackgroundNormal=26,27,38
    DecorationFocus=122,162,247
    DecorationHover=122,162,247
    ForegroundActive=169,177,214
    ForegroundInactive=169,177,214
    ForegroundLink=169,177,214
    ForegroundNegative=247,118,142
    ForegroundNeutral=122,162,247
    ForegroundNormal=169,177,214
    ForegroundPositive=158,206,106
    ForegroundVisited=169,177,214
    [Colors:Selection]
    BackgroundAlternate=122,162,247
    BackgroundNormal=122,162,247
    DecorationFocus=122,162,247
    DecorationHover=122,162,247
    ForegroundActive=26,27,38
    ForegroundInactive=26,27,38
    ForegroundLink=26,27,38
    ForegroundNegative=247,118,142
    ForegroundNeutral=122,162,247
    ForegroundNormal=26,27,38
    ForegroundPositive=158,206,106
    ForegroundVisited=26,27,38
    [Colors:Tooltip]
    BackgroundAlternate=22,22,30
    BackgroundNormal=26,27,38
    DecorationFocus=122,162,247
    DecorationHover=122,162,247
    ForegroundActive=169,177,214
    ForegroundInactive=169,177,214
    ForegroundLink=169,177,214
    ForegroundNegative=247,118,142
    ForegroundNeutral=122,162,247
    ForegroundNormal=169,177,214
    ForegroundPositive=158,206,106
    ForegroundVisited=169,177,214
    [Colors:View]
    BackgroundAlternate=22,22,30
    BackgroundNormal=26,27,38
    DecorationFocus=122,162,247
    DecorationHover=122,162,247
    ForegroundActive=169,177,214
    ForegroundInactive=169,177,214
    ForegroundLink=169,177,214
    ForegroundNegative=247,118,142
    ForegroundNeutral=122,162,247
    ForegroundNormal=169,177,214
    ForegroundPositive=158,206,106
    ForegroundVisited=169,177,214
    [Colors:Window]
    BackgroundAlternate=22,22,30
    BackgroundNormal=26,27,38
    DecorationFocus=122,162,247
    DecorationHover=122,162,247
    ForegroundActive=169,177,214
    ForegroundInactive=169,177,214
    ForegroundLink=169,177,214
    ForegroundNegative=247,118,142
    ForegroundNeutral=122,162,247
    ForegroundNormal=169,177,214
    ForegroundPositive=158,206,106
    ForegroundVisited=169,177,214
    [General]
    ColorScheme=TokyoNight
    Name=Tokyo Night
    [WM]
    activeBackground=26,27,38
    activeBlend=224,175,104
    activeForeground=169,177,214
    inactiveBackground=26,27,38
    inactiveBlend=68,75,106
    inactiveForeground=169,177,214
  '';

  # Garante que o Dolphin use o color scheme TokyoNight do Stylix,
  # lido de ~/.config/kdeglobals (precedência sobre XDG_CONFIG_DIRS).
  home.file.".config/kdeglobals" = {
    force = true;
    text = ''
      [General]
      ColorScheme=TokyoNight
      TerminalApplication=kitty
      [Icons]
      Theme=Papirus-Dark
      [UiSettings]
      ColorScheme=TokyoNight
    '';
  };
}
