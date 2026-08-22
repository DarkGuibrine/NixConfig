{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{
  imports = [
    ./noctalia.nix
    inputs.noctalia.homeModules.default
    inputs.umbriel.homeModules.default
  ];

  home.sessionVariables = {
    NIXOS_OZONE_WL = "1";
  };

  ## Umbriel declarativo via TOML (serializado pelo módulo programs.umbriel).
  programs.umbriel = {
    enable = true;
    settings = {
      general = {
        autostart = [ "noctalia" ];
        mod_key = "Alt";
        xwayland = true;
        show_cheatsheet = false;
        focus_on_activate = false;
      };

      workspaces = {
        back_and_forth = false;
      };

      colors = {
        background = "#${config.lib.stylix.colors.base00}FF";
        text_primary = "#${config.lib.stylix.colors.base05}FF";
        accent_primary = "#${config.lib.stylix.colors.base0D}FF";
      };

      appearance = {
        prefer_no_csd = true;
        border_width = 2;
        outer_border_width = 0;
        corner_radius = 5;
        border_focused = "#${config.lib.stylix.colors.base0D}FF";
        border_unfocused = "#${config.lib.stylix.colors.base02}FF";
        animation_ms = 300;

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
          color = "#0000007F";
        };
      };

      overview = {
        zoom = 0.5;
      };

      hot_corners = {
        top_left = {
          enabled = true;
          delay_ms = 500;
          action = "overview-open";
        };
      };

      layout = {
        mode = "scrolling";
        gap = 3;
        width_presets = [ 0.333 0.5 0.667 ];
        scrolling = {
          default_width_fraction = 0.5;
          center_underfull_strip = true;
        };
      };

      # Monitor principal (conector visto em `umbriel outputs`)
      output = {
        "DP-1" = {
          mode = "1920x1080@143.981000";
          scale = 1.0;
          vrr = "fullscreen";
          workspaces = 9;
        };
      };

      input = {
        middle_click_paste = false;
        keyboard = {
          layout = "us";
          variant = "altgr-intl";
          repeat_rate = 25;
          repeat_delay = 600;
        };
        touchpad = {
          tap = true;
          natural_scroll = true;
        };
        mouse = {
          accel_profile = "flat";
          sensitivity = 0.0;
          scroll_wheel_step = 60;
        };
        cursor = {
          size = 24;
          hide_when_typing = false;
        };
        focus = {
          follows_mouse = false;
        };
      };

      keybinds = {
        # Apps
        "Mod+T" = "spawn:kitty";
        "Mod+Return" = "spawn:kitty";
        "Mod+E" = "spawn:dolphin";

        # Noctalia IPC
        "Mod+D" = "spawn:noctalia msg panel-toggle launcher";
        "Mod+S" = "spawn:noctalia msg panel-toggle control-center";
        #"Mod+Comma" = "spawn:noctalia msg settings-toggle";
        "Mod+Tab" = "spawn:noctalia msg window-switcher";
        "Mod+V" = "spawn:noctalia msg panel-toggle clipboard";

        # Áudio (OSD do Noctalia, passo de 2%)
        "XF86AudioRaiseVolume" = "spawn:noctalia msg volume-up 2%";
        "XF86AudioLowerVolume" = "spawn:noctalia msg volume-down 2%";
        "XF86AudioMute" = "spawn:noctalia msg volume-mute";
        "XF86AudioMicMute" = "spawn:noctalia msg mic-mute";

        # Mídia
        "XF86AudioPlay" = "spawn:noctalia msg media toggle";
        "XF86AudioNext" = "spawn:noctalia msg media next";
        "XF86AudioPrev" = "spawn:noctalia msg media previous";
        "XF86AudioStop" = "spawn:noctalia msg media stop";

        # Brilho (Noctalia + ddcutil; monitor externo DP-1 não usa brightnessctl)
        "XF86MonBrightnessUp" = "spawn:noctalia msg brightness-up";
        "XF86MonBrightnessDown" = "spawn:noctalia msg brightness-down";

        # Screenshots
        "Print" = "spawn:noctalia msg screenshot-region";
        "Shift+Print" = "spawn:noctalia msg screenshot-fullscreen";

        # Gravação de tela (plugin screen_recorder)
        "Mod+F9" = "spawn:noctalia msg plugin noctalia/screen_recorder:service all toggle";
        "Mod+Ctrl+R" = "spawn:noctalia msg plugin noctalia/screen_recorder:service all replay-toggle";
        "Mod+Ctrl+Shift+R" = "spawn:noctalia msg plugin noctalia/screen_recorder:service all replay-save";

        # Notificações & tema
        "Mod+N" = "spawn:noctalia msg notification-dnd-toggle";
        "Mod+Shift+T" = "spawn:noctalia msg theme-mode-toggle";

        # Caffeine, night light e power profile
        "Mod+Shift+C" = "spawn:noctalia msg caffeine-toggle";
        "Mod+Shift+N" = "spawn:noctalia msg nightlight-toggle";
        "Mod+P" = "spawn:noctalia msg power-cycle";

        # Janelas
        "Mod+Q" = "window-close";
        "Mod+Shift+Q" = "session-quit";
        "Mod+Escape" = "session-quit";
        "Mod+Enter" = "window-toggle-fullscreen";
        "Mod+F" = "window-toggle-maximize";
        "Mod+M" = "window-toggle-maximize-to-edges";
        "Mod+Shift+Space" = "window-move-to-scratchpad";
        "Mod+Space" = "scratchpad-toggle";
        "Mod+Ctrl+Space" = "window-restore-from-scratchpad";
        "Mod+Ctrl+Tab" = "scratchpad-focus-next";
        "Mod+C" = "window-center";
        "Mod+R" = "workspace-set-layout:toggle";
        "Mod+Shift+E" = "config-reload";
        "Mod+Shift+S" = "spawn:noctalia msg screenshot";

        # Largura de coluna
        "Mod+Minus" = "window-set-width:0.5";
        "Mod+Plus" = "window-set-width:1.0";
        "Mod+BracketRight" = "window-set-width:0.75";
        "Mod+BracketLeft" = "window-set-width:0.25";
        "Mod+Shift+R" = "window-cycle-width";

        # Foco
        "Mod+Left" = "window-focus-left";
        "Mod+Right" = "window-focus-right";
        "Mod+Up" = "window-focus-up";
        "Mod+Down" = "window-focus-down";
        "Mod+Home" = "window-focus-next";
        # Foco mouse
        "Mod+WheelUp" = "window-focus-left";
        "Mod+WheelDown" = "window-focus-right";
        "Mod+Shift+WheelUp" = "column-move-left";
        "Mod+Shift+WheelDown" = "column-move-right";
        "Mod+MouseMiddle" = "overview-toggle";

        # Mover
        "Mod+Shift+Left" = "column-move-left";
        "Mod+Shift+Right" = "column-move-right";
        "Mod+Shift+Up" = "window-move-up";
        "Mod+Shift+Down" = "window-move-down";

        # Workspaces
        "Mod+1" = "workspace-switch:1";
        "Mod+2" = "workspace-switch:2";
        "Mod+3" = "workspace-switch:3";
        "Mod+4" = "workspace-switch:4";
        "Mod+5" = "workspace-switch:5";
        "Mod+6" = "workspace-switch:6";
        "Mod+7" = "workspace-switch:7";
        "Mod+8" = "workspace-switch:8";
        "Mod+9" = "workspace-switch:9";
        "Mod+Shift+1" = "window-move-to-workspace:1";
        "Mod+Shift+2" = "window-move-to-workspace:2";
        "Mod+Shift+3" = "window-move-to-workspace:3";
        "Mod+Shift+4" = "window-move-to-workspace:4";
        "Mod+Shift+5" = "window-move-to-workspace:5";
        "Mod+Shift+6" = "window-move-to-workspace:6";
        "Mod+Shift+7" = "window-move-to-workspace:7";
        "Mod+Shift+8" = "window-move-to-workspace:8";
        "Mod+Shift+9" = "window-move-to-workspace:9";
        "Mod+Page_Down" = "workspace-next";
        "Mod+Page_Up" = "workspace-previous";

        # Overview / ajuda
        "Mod+O" = "overview-toggle";
        "Mod+Shift+Slash" = "cheatsheet-toggle";

        # Launcher Noctalia (Mod solto)
        #"Mod" = "spawn:noctalia msg panel-toggle launcher";
      };

      # Regras de janela
      window_rule = [
        # Enable blur for every window
        { blur = true; }

        # Narrow columns for terminals and file managers
        {
          match.app_id = "^(Alacritty|kitty|org\\.gnome\\.Nautilus)$";
          default_width = 0.33;
        }

        # Wide columns for browsers
        {
          match.app_id = "^(helium|chromium)$";
          default_width = 0.75;
        }

        # Always use VRR while a game is focused, even when the output policy disables it
        {
          match.app_id = "^(steam_app_[0-9]+|gamescope)$";
          vrr = "always";
        }

        # Slight transparency for editors and file managers
        {
          match.app_id = "^(code|org\\.gnome\\.Nautilus)$";
          opacity = 0.97;
        }

        # Float utility windows
        {
          match.app_id = "^(Emulator|zenity|xdg-desktop-portal|qalculate-gtk|org\\.pulseaudio\\.pavucontrol)$";
          default_floating = true;
        }

        # Float common dialogs by title
        {
          match.title = "^(Open File|Select|Choose a wallpaper|Open Folder|Save As|Library|Choose Where to Download|File Operation Progress|Rename|Copy Files|Move Files|Search Files)";
          default_floating = true;
        }

        # Games on workspace 3
        {
          match.app_id = "^(steam.*|com\\.heroicgameslauncher\\.hgl|lutris|com\\.usebottles\\.bottles|wine|retroarch)$";
          default_workspace = 3;
        }

        # Games fullscreen
        {
          match.app_id = "^(steam_proton|steam_app.*|com\\.heroicgameslauncher\\.hgl|lutris|com\\.usebottles\\.bottles|wine|retroarch)$";
          default_fullscreen = true;
        }

        # Steam notification toasts
        {
          match.title = "^notificationtoasts_.+_desktop";
          default_position = { x = 0; y = 0; anchor = "bottom_right"; };
          default_focused = false;
          default_pinned = true;
        }

        # Noctalia settings
        {
          match.app_id = "^dev.noctalia.Noctalia$";
          default_floating = true;
          default_size = [ 1020 900 ];
          blur_popups = false;
        }

        # Noctalia share picker
        {
          match.app_id = "^dev.noctalia.UmbrielSharePicker$";
          default_floating = true;
          default_size = [ 800 600 ];
          default_position = { x = 32; y = 32; anchor = "bottom_right"; };
        }

        # Swash
        {
          match.app_id = "^dev.lemmy.swash$";
          default_floating = true;
          default_size = [ 1000 900 ];
        }

        # Dim unfocused windows
        {
          match.is_focused = false;
          opacity = 0.85;
        }

        {
          match.is_focused = true;
          opacity = 1.0;
        }
      ];

      # Regras de layer-shell (blur no painel do Noctalia)
      layer_rule = [
        {
          match.namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd|desktop-widget-[^\"]*)$";
          blur = true;
          blur_popups = true;
          blur_ignore_alpha = 0.5;
        }
      ];
    };
  };

  stylix.targets.noctalia.enable = true;
  stylix.targets.kde.enable = true;

  # Mesmo color scheme do Stylix para o Dolphin (apps KDE não pegam do profile).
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
