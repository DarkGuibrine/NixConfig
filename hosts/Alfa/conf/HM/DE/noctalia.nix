{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{
  home.sessionVariables = {
    TERMINAL = "kitty";
  };

  ## Noctalia 100% declarativo via home-manager.
  ## Fonte: overrides da GUI salvos em ~/.local/state/noctalia/settings.toml.
  ## Nota: o target do stylix injeta [theme] (source=custom, custom_palette=stylix),
  ## [theme.templates] acima é independente do source do palette.
  programs.noctalia = {
    enable = true;
    systemd.enable = true;
    settings = {
      # ── Shell ──────────────────────────────────────────────────────────
      shell = {
        telemetry_enabled = false;
        offline_mode = false;
        panel.transparency_mode = "solid";
        panel.floating_layer = "top";
        panel.shadow = false;
        popup_shadows = true;
        polkit_agent = true;
        setup_wizard_enabled = false;
        greeter_sync.auto_sync = true;
        launch_apps_as_systemd_services = true;
        # Doc shell/: requer rodar como user unit (systemd.enable acima).
        font_family = config.stylix.fonts.sansSerif.name;
        app_icon_colorize = false;
        settings_show_advanced = true;
        screen_time_enabled = true;
        clipboard_image_action_command = "satty -f -";
        window_switcher = {
          mru = true;
        };
        mpris.blacklist = [ "whatsapp" ];
        launcher = {
          categories = true;
          app_grid = true;
          sort_by_usage = false;
          show_app_actions = true;
          providers.calculator.global = true;
          providers.emoji.prefix = "emo";
          providers.wallpaper.prefix = "wall";
          providers.windows.prefix = "win";
        };
        screenshot = {
          confirm_region = true;
          copy_to_clipboard = true;
        };
      };

      # ── Barra ──────────────────────────────────────────────────────────
      bar.default = {
        position = "left";
        thickness = 36;
        margin_ends = 0;
        radius = 0;
        shadow = false;
        contact_shadow = false;
        font_family = config.stylix.fonts.sansSerif.name;
        layer = "top";
        capsule = true;
        capsule_fill = "surface_variant";
        hover_highlight = true;
        start = [
          "session"
          "launcher"
          "workspaces"
        ];
        end = [
          "media"
          "notifications"
          "clipboard"
          "bluetooth"
          "volume"
          "w-engine-widget"
          "umbriel"
          "bar"
          "tray"
          "recorder"
        ];
        dead_zone.actions = {
          middle = "exec kitty";
          scroll_up = "volume-up";
          scroll_down = "volume-down";
        };
      };

      # ── Brilho ─────────────────────────────────────────────────────────
      brightness = {
        enable_ddcutil = true;
        sync_all_monitors = true;
      };

      # ── Calendario ─────────────────────────────────────────────────────
      calendar = {
        enabled = true;
        account.personal_google = {
          type = "google";
        };
      };

      # ── Dock ───────────────────────────────────────────────────────────
      dock = {
        enabled = true;
        icon_size = 32;
        shadow = false;
        magnification = true;
        magnification_scale = 1.45;
        active_scale = 1.0;
        inactive_scale = 0.85;
        show_running = true;
        show_dots = true;
        launcher_position = "start";
        pinned = [
          "Dolphin"
          "dev.zed.Zed"
          "org.telegram.desktop"
          "kitty"
          "com.github.th-ch.youtube-music"
          "equibop"
          "zen-beta"
        ];
        reserve_space = false;
        smart_auto_hide = true;
      };

      # ── Localização ────────────────────────────────────────────────────
      location = {
        address = "Riachao Do Jacuipe, Brasil";
        latitude = -11.81;
        longitude = -39.39;
      };

      # ── Notificações ───────────────────────────────────────────────────
      notification = {
        position = "top_right";
        layer = "top";
        border = true;
        collapse_on_dismiss = true;
        max_visible = 6;
      };

      # ── Idle (bloqueio e desligar tela) ────────────────────────────────
      idle = {
        behavior_order = [
          "lock"
          "screen-off"
        ];
        behavior.lock = {
          timeout = 600;
          action = "lock";
          enabled = false;
        };
        behavior.screen-off = {
          timeout = 660;
          action = "screen_off";
          enabled = false;
        };
      };

      # ── Night Light ────────────────────────────────────────────────────
      nightlight = {
        enabled = false;
        temperature_day = 6500;
        temperature_night = 4000;
      };

      # ── Clima ──────────────────────────────────────────────────────────
      weather = {
        enabled = true;
        refresh_minutes = 30;
        unit = "metric";
      };

      # ── System Monitor ─────────────────────────────────────────────────
      system.monitor = {
        enabled = true;
      };

      # ── Hooks ──────────────────────────────────────────────────────────
      hooks = {
        session_locked = "playerctl pause";
        session_unlocked = "playerctl play";
      };

      # ── Widgets da tela de bloqueio ────────────────────────────────────
      lockscreen_widgets = {
        enabled = true;
        widget_order = [
          "lockscreen-login-box@DP-1"
          "lockscreen-clock@DP-1"
        ];
        grid = {
          cell_size = 16;
          major_interval = 4;
          visible = true;
        };
        widget."lockscreen-clock@DP-1" = {
          type = "clock";
          output = "DP-1";
          cx = 960.0;
          cy = 300.0;
          rotation = 0.0;
          settings = {
            format = "{:%H:%M}";
            background_opacity = 0.0;
          };
        };
        widget."lockscreen-login-box@DP-1" = {
          type = "login_box";
          output = "DP-1";
          box_width = 810.0;
          box_height = 196.0;
          cx = 960.0;
          cy = 898.0;
          rotation = 0.0;
          settings = {
            background_color = "surface_variant";
            background_opacity = 0.88;
            background_radius = 12.0;
            center_password_text = false;
            input_opacity = 1.0;
            input_radius = 6.0;
            layout = "regular";
            show_caps_lock = true;
            show_keyboard_layout = true;
            show_login_button = true;
            show_media = true;
            show_session_buttons = true;
            show_unlock_hint = true;
            show_weather = true;
          };
        };
      };

      # ── Backdrop ───────────────────────────────────────────────────────
      backdrop = {
        enabled = true;
        blur_intensity = 0.5;
        tint_intensity = 0.3;
      };

      # ── Plugins ────────────────────────────────────────────────────────
      plugins.enabled = [
        "icefish/phone-operate"
        "noctalia/screen_recorder"
        "noctalia/umbriel-companion"
        "tadomika_ari/w-engine"
      ];

      plugin_settings."noctalia/screen_recorder" = {
        audio_codec = "aac";
        audio_source = "both";
        color_range = "full";
        directory = "/home/gui/Vídeos";
        hide_inactive = true;
        video_source = "focused";
      };

      plugin_settings."icefish/phone-operate" = {
        state_update_interval = 30;
        enable_charging_animation = true;
        show_device_name = false;
        battery_display = "hidden";
        language = "en";
        enable_clipboard_action = true;
        panel_placement = "attached";
        max_size = 1920;
        bit_rate = 8;
        max_fps = 60;
        turn_screen_off = false;
        record = false;
        record_max_files = 10;
        poll_interval_ms = 3000;
      };

      # ── Tema ───────────────────────────────────────────────────────────
      # Doc: theming/ + app-theming/. O target Stylix (HM/configs/stylix.nix)
      # injeta source=custom/custom_palette=stylix; aqui definimos mode e
      # os templates. IMPORTANTE: builtin_ids/community_ids sem os
      # enable_* = true não fazem nada.
      theme = {
        mode = "dark";
        shell_mode = "follow";
        templates = {
          enable_builtin_templates = true;
          enable_community_templates = true;
          # Templates "builtin" (compilados no Noctalia 5.0.1).
          # Inclui apps ainda não instalados: ao instalar, já vêm tematizados.
          # Qt/KDE (Dolphin e afins) fica por conta do Stylix (targets.kde +
          # platformTheme kde) — não entra aqui pra não ter dois escribas.
          # Umbriel (compositor) vem por template oficial: doc templates/
          # official/umbriel — gera ~/.config/umbriel/noctalia.toml.
          builtin_ids = [
            "alacritty"
            "btop"
            "cava"
            "foot"
            "ghostty"
            "helix"
            "wezterm"
            "umbriel"
          ];
          # Templates da comunidade (noctalia-dev/community-templates).
          # Mesma lógica: os que já instalou + os que pode baixar.
          community_ids = [
            "opencode"
            "pear-desktop"
            "discord"
            "telegram"
            "zed"
            "heroiclauncher"
            "prismlauncher"
            "steam"
            "obs"
            "papirus-icons"
            "fastfetch"
            # ainda não instalado (fica pronto ao baixar)
            "blender"
            "brave"
            "claude-code"
            "codex"
            "darktable"
            "feishin"
            "gimp"
            "glow"
            "inkscape"
            "libreoffice"
            "mailspring"
            "micro"
            "neovim"
            "obsidian"
            "rio"
            "vscode"
            "whitesur-icons"
            "yazi"
            "zathura"
            "zellij"
          ];
        };
      };

      # ── Wallpaper ──────────────────────────────────────────────────────
      # Doc: desktop/wallpaper/. fill_mode crop = cobre a tela (padrão).
      # fill_color usa role da paleta (segue o tema); default.path segue
      # o Stylix (fonte única) — a GUI grava override em settings.toml.
      wallpaper = {
        enabled = true;
        directory = "";
        fill_mode = "fit";
        fill_color = "surface";
        transition = [
          "fade"
          "wipe"
          "disc"
        ];
        transition_duration = 1500;
        transition_on_startup = false;
        automation = {
          enabled = false;
          interval_seconds = 1800;
          order = "random";
          recursive = false;
        };
        default.path = "${config.stylix.image}";
      };

      # ── Widgets de plugin na barra ─────────────────────────────────────
      widget = {
        bar.type = "icefish/phone-operate:status";
        umbriel.type = "noctalia/umbriel-companion:bar";
        recorder.type = "noctalia/screen_recorder:recorder";
        "w-engine-widget".type = "tadomika_ari/w-engine:w-engine-widget";
        tray.drawer = true;
        notifications.hide_when_no_unread = true;
      };
    };
  };
}
