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
        # O shell sobe pelo serviço systemd do módulo programs.noctalia
        # (programs.noctalia.systemd.enable). Não iniciar aqui também, senão
        # sobe duas instâncias ("noctalia is already running") e o serviço falha.
        autostart = [ ];
        mod_key = "Alt";
        xwayland = true;
        show_cheatsheet = false;
        focus_on_activate = false;
        honor_restored_maximize = true;
      };

      # Exportado ao session; exige restart do Umbriel (doc: Configuration).
      environment = {
        PROTON_ENABLE_WAYLAND = "1";
        DXVK_HDR = "1";
        ELECTRON_OZONE_PLATFORM_HINT = "auto";
        SDL_VIDEODRIVER = "wayland";
      };

      workspaces = {
        back_and_forth = false;
        empty_above = false;
      };

      colors = {
        background = "#${config.lib.stylix.colors.base00}FF";
        text_primary = "#${config.lib.stylix.colors.base05}FF";
        text_muted = "#${config.lib.stylix.colors.base03}FF";
        accent_primary = "#${config.lib.stylix.colors.base0D}FF";
        accent_secondary = "#${config.lib.stylix.colors.base0A}FF";
        warning = "#${config.lib.stylix.colors.base0A}FF";
        error = "#${config.lib.stylix.colors.base08}FF";
        insert_hint = "#${config.lib.stylix.colors.base0D}80";
        backdrop = "#${config.lib.stylix.colors.base00}FF";
        shadow = "#00000080";
        border = {
          focused = "#${config.lib.stylix.colors.base0D}FF";
          unfocused = "#${config.lib.stylix.colors.base01}FF";
          scratchpad_focused = "#${config.lib.stylix.colors.base0A}FF";
          scratchpad_unfocused = "#${config.lib.stylix.colors.base02}FF";
          outer = "#${config.lib.stylix.colors.base00}FF";
        };
        overview = {
          background_tint = "#${config.lib.stylix.colors.base00}AA";
          workspace_background = "#${config.lib.stylix.colors.base00}66";
          badge = "#${config.lib.stylix.colors.base0D}FF";
        };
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
        windows_move = {
          curve = "snappy";
        };
        workspaces = { };
        overview = { };
        scratchpad = {
          enabled = true;
          dim = 0.5;
          blur = true;
          scale = 0.0;
        };
        border = {
          enabled = true;
          duration_ms = 200;
        };
        dim_unfocused = {
          enabled = false;
        };
        layers = {
          enabled = true;
        };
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
          action = "spawn:noctalia msg panel-toggle launcher";
        };
      };

      layout = {
        mode = "scrolling";
        gap = 3;
        width_presets = [
          0.333
          0.5
          0.667
        ];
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
          tearing = true;
          hdr = "auto";
          direct_scanout = true;
          workspaces = "dynamic";
          min_workspaces = 5;
        };
      };

      input = {
        middle_click_paste = false;
        keyboard = {
          layout = "us";
          variant = "altgr-intl";
          repeat_rate = 25;
          repeat_delay = 600;
          numlock_toggle = true;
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
          hardware_cursor = true;
          hide_when_typing = false;
          follows_focus = false;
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
        "XF86AudioRaiseVolume" = "spawn:noctalia msg volume-up";
        "XF86AudioLowerVolume" = "spawn:noctalia msg volume-down";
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

        # Screenshots (submap)
        "Mod+Shift+S" = {
          action = "submap:screenshot";
          repeat = false;
        };
        "submap[screenshot],r" = {
          action = "spawn:noctalia msg screenshot-region";
          submap = "reset";
        };
        "submap[screenshot],f" = {
          action = "spawn:noctalia msg screenshot-fullscreen";
          submap = "reset";
        };
        "submap[screenshot],w" = {
          action = "spawn:noctalia msg screenshot-window";
          submap = "reset";
        };
        "submap[screenshot],Escape" = "submap:reset";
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
        "Mod+Shift+O" = "dpms-off";

        # Janelas
        "Mod+Q" = "window-close";
        "Mod+Shift+Q" = "session-quit";
        "Mod+Escape" = "session-quit";
        "Mod+Shift+L" = "spawn:noctalia msg session lock";
        "Mod+f11" = "window-toggle-fullscreen";
        "Mod+F" = "window-toggle-maximize";
        "Mod+M" = "window-toggle-maximize-to-edges";
        "Mod+Shift+P" = "window-toggle-pinned";
        "Mod+Ctrl+Right" = "window-swap-next";
        "Mod+Ctrl+Left" = "window-swap-previous";
        "Mod+Shift+Space" = "window-move-to-scratchpad";
        "Mod+Space" = "scratchpad-toggle";
        "Mod+Ctrl+Space" = "window-restore-from-scratchpad";
        "Mod+Ctrl+Tab" = "scratchpad-focus-next";
        "Mod+C" = "window-center";
        "Mod+R" = "workspace-set-layout:toggle";
        "Mod+Ctrl+1" = "workspace-set-layout:scrolling";
        "Mod+Ctrl+2" = "workspace-set-layout:dwindle";
        "Mod+Ctrl+3" = "workspace-set-layout:master";
        "Mod+Shift+E" = "config-reload";

        # Largura de coluna
        "Mod+Minus" = "window-set-width:0.5";
        "Mod+Plus" = "window-set-width:1.0";
        "Mod+BracketRight" = "window-set-width:0.75";
        "Mod+BracketLeft" = "window-set-width:0.25";
        "Mod+Shift+R" = "window-cycle-width";
        "Mod+Alt+R" = "window-cycle-height";
        "Mod+Alt+Shift+R" = "window-cycle-height-back";

        # Foco
        "Mod+Left" = "window-focus-left";
        "Mod+Right" = "window-focus-right";
        "Mod+Up" = "window-focus-up";
        "Mod+Down" = "window-focus-down";
        "Mod+Home" = "window-focus-next";
        "Mod+Grave" = "window-focus-last";
        "Mod+BackSpace" = "window-consume-or-expel-left";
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
        "Mod+Shift+Home" = "column-move-to-first";
        "Mod+Shift+End" = "column-move-to-last";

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
        "Mod+0" = "workspace-focus-last";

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

        # Always use VRR while a game is focused, even when the output policy disables it
        {
          match.app_id = "^(steam_app_[0-9]+|gamescope)$";
          vrr = "always";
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
        # Games on workspace 2
        {
          match.app_id = "^(steam.*|com\\.heroicgameslauncher\\.hgl|lutris|com\\.usebottles\\.bottles|retroarch)$";
          default_workspace = 2;
        }
        # Games fullscreen
        {
          match.app_id = "^(steam_proton|steam_app.*|com\\.heroicgameslauncher\\.hgl|lutris|com\\.usebottles\\.bottles|retroarch)$";
          default_fullscreen = true;
        }
        # Steam notification toasts
        {
          match.title = "^notificationtoasts_.+_desktop";
          default_position = {
            x = 0;
            y = 0;
            anchor = "bottom_right";
          };
          default_focused = false;
          default_pinned = true;
        }
        # Noctalia settings
        {
          match.app_id = "^dev.noctalia.Noctalia$";
          default_floating = true;
          default_size = [
            1020
            900
          ];
          blur_popups = false;
        }
        # Noctalia share picker
        {
          match.app_id = "^dev.noctalia.UmbrielSharePicker$";
          default_floating = true;
          default_size = [
            800
            600
          ];
          default_position = {
            x = 32;
            y = 32;
            anchor = "bottom_right";
          };
        }
        # Swash
        {
          match.app_id = "^dev.lemmy.swash$";
          default_floating = true;
          default_size = [
            1000
            900
          ];
        }
        # Tearing for fullscreen games (output must have tearing = true)
        {
          match.app_id = "^(steam_app_[0-9]+|gamescope)$";
          tearing = true;
        }
        # Auto-fullscreen and VRR for game content type
        {
          match.content_type = "game";
          vrr = "always";
          default_fullscreen = true;
        }
        # Proton/Wine games via xdg_tag
        {
          match.xdg_tag = "^proton-game$";
          default_fullscreen = true;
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

  # Exposição do colorscheme/look-and-feel do Stylix em ~/.local/share e o
  # kdeglobals (ícones/scheme) do usuário ficam centralizados em
  # conf/HM/configs/stylix.nix.

  stylix.targets.noctalia.enable = true;

  # O alvo `qt` do Home Manager se auto-habilita com a integração
  # NixOS -> HM (nixosConfig != null), então precisa ser desligado aqui
  # também, senão o módulo qt5ct/kvantum volta a sobrescrever o tema Qt.
  stylix.targets.qt.enable = lib.mkForce false;

  # Determinístico: usa os bins do plasma-workspace em vez de adivinhar
  # caminhos (get_exe) na ativação do tema KDE do Stylix.
  stylix.targets.kde.enable = true;
  stylix.targets.kde.plasmaWorkspacePackage = pkgs.kdePackages.plasma-workspace;

}
