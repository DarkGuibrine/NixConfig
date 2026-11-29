{ lib, ... }:
{
  nixos.desktop-noctalia =
    {
      inputs,
      pkgs,
      ...
    }:
    {
      imports = [ inputs.noctalia.nixosModules.default ];

      programs.noctalia = {
        enable = true;
        recommendedServices.enable = true;
      };

      services = {
        power-profiles-daemon.enable = lib.mkDefault true;
        upower.enable = true;
        udev.packages = [ pkgs.ddcutil ];
      };

      environment.systemPackages = [ pkgs.ddcutil ];
    };
  home.desktop-noctalia =
    {
      config,
      hostDesktop,
      inputs,
      pkgs,
      ...
    }:
    let
      isUmbriel = hostDesktop == "umbriel";
      isNiri = hostDesktop == "niri";
    in
    {
      imports = [ inputs.noctalia.homeModules.default ];

      home = {
        sessionVariables.TERMINAL = "kitty";

        # Dependências de runtime de hooks, plugins e post-hooks de templates:
        # - cliphist: histórico persistente de clipboard no Wayland
        # - ffmpeg-headless: extração de miniaturas e cores de vídeo no tadomika_ari/w-engine
        # - jq: post-hooks de antigravity, pear-desktop e fastfetch
        # - playerctl: hooks session_locked / session_unlocked
        # - slurp: captura de região do noctalia/screen_recorder
        # - linux-wallpaperengine: plugin tadomika_ari/w-engine
        # - wl-clipboard: utilitários de clipboard Wayland
        packages = with pkgs; [
          cliphist
          ffmpeg-headless
          jq
          linux-wallpaperengine
          playerctl
          slurp
          wl-clipboard
        ];
      };

      # Mantém conteúdo copiado no Wayland disponível após fechar o app de origem
      services.wl-clip-persist = {
        enable = true;
        clipboardType = "regular";
      };

      programs.noctalia = {
        enable = true;
        systemd.enable = true;

        # Opções como `shell.font_family`, `theme.{source,custom_palette,mode}`,
        # `{dock,notification,osd}.background_opacity` e `wallpaper.default.path`
        # vêm automaticamente de `stylix.targets.noctalia`.
        settings = {
          shell = {
            avatar_path = "${config.home.homeDirectory}/Downloads/Fotos/Fotos perfil/kashira.png";
            umbriel_overview_type_to_launch_enabled = isUmbriel;
            umbriel_overview_close_on_launch_enabled = isUmbriel;
            umbriel_audio_provider_enabled = isUmbriel;
            niri_overview_type_to_launch_enabled = isNiri;
            niri_overview_close_on_launch_enabled = isNiri;
            telemetry_enabled = false;
            offline_mode = false;
            panel = {
              transparency_mode = "solid";
              floating_layer = "top";
              shadow = false;
            };
            popup_shadows = true;
            polkit_agent = true;
            setup_wizard_enabled = false;
            greeter_sync.auto_sync = true;
            launch_apps_as_systemd_services = true;
            settings_show_advanced = true;
            screen_time_enabled = true;
            window_switcher.mru = true;
            mpris.blacklist = [ "whatsapp" ];
            launcher = {
              categories = true;
              app_grid = false;
              default_view = "all";
              sort_by_usage = false;
              show_app_actions = false;
              width = 600;
              providers = {
                calculator.global = true;
                emoji.prefix = "emo";
                wallpaper.prefix = "wall";
                windows.prefix = "win";
              };
            };
            screenshot = {
              confirm_region = true;
              copy_to_clipboard = true;
            };
            session.actions = [
              {
                action = "lock";
                countdown_seconds = 0.0;
                enabled = true;
                shortcut = "1";
                variant = "default";
              }
              {
                action = "logout";
                countdown_seconds = 0.0;
                enabled = true;
                shortcut = "2";
                variant = "default";
              }
              {
                action = "lock_and_suspend";
                countdown_seconds = 0.0;
                enabled = false;
                shortcut = "3";
                variant = "default";
              }
              {
                action = "reboot";
                countdown_seconds = 0.0;
                enabled = true;
                shortcut = "4";
                variant = "default";
              }
              {
                action = "shutdown";
                countdown_seconds = 0.0;
                enabled = true;
                shortcut = "5";
                variant = "destructive";
              }
            ];
          };

          bar.default = {
            position = "left";
            thickness = 36;
            margin_ends = 0;
            radius = 0;
            shadow = false;
            contact_shadow = false;
            layer = "top";
            capsule = true;
            capsule_fill = "surface_container";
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
            ]
            ++ lib.optional isUmbriel "umbriel"
            ++ [
              "phone_connect"
              "tray"
              "recorder"
            ];
            dead_zone.actions = {
              right = "panel-toggle control-center";
              middle = "exec kitty";
              scroll_up = "volume-up";
              scroll_down = "volume-down";
            };
          };

          brightness = {
            enable_ddcutil = true;
            sync_all_monitors = true;
          };

          calendar = {
            enabled = true;
            dedupe_events = true;
            account = {
              personal_google.type = "google";
            };
          };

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
            launcher_position = "none";
            pinned = [
              "dev.noctalia.luciole"
              "org.kde.dolphin"
              "dev.zed.Zed"
              "opencode-desktop"
              "org.telegram.desktop"
              "kitty"
              "com.github.th-ch.youtube-music"
              "equibop"
              "zen-beta"
            ];
            reserve_space = false;
            smart_auto_hide = true;
          };

          location = {
            address = "Riachao Do Jacuipe, Brasil";
            latitude = -11.81;
            longitude = -39.39;
          };

          notification = {
            position = "top_right";
            layer = "top";
            border = true;
            collapse_on_dismiss = true;
            max_visible = 6;
            enable_daemon = true;
            keep_dismissed_in_history = true;
          };

          idle = {
            behavior_order = [
              "lock"
              "screen-off"
            ];
            behavior = {
              lock = {
                timeout = 600;
                action = "lock";
                enabled = false;
              };
              screen-off = {
                timeout = 660;
                action = "screen_off";
                enabled = false;
              };
            };
          };

          nightlight = {
            enabled = false;
            temperature_day = 6500;
            temperature_night = 4000;
          };

          weather = {
            enabled = true;
            refresh_minutes = 30;
            unit = "metric";
          };

          control_center = {
            sidebar = "compact";
            hidden_tabs = [ "screen-time" ];
          };

          desktop_widgets.enabled = true;
          system.monitor.enabled = true;

          hooks = {
            session_locked = [ "playerctl pause" ];
            started = [ "noctalia msg panel-toggle launcher" ];
          };

          widget = {
            phone_connect.type = "icefish/phone-connect:bar";
            recorder.type = "noctalia/screen_recorder:recorder";
            "w-engine-widget".type = "tadomika_ari/w-engine:w-engine-widget";
            tray.drawer = true;
            notifications.hide_when_no_unread = true;
          }
          // lib.optionalAttrs isUmbriel {
            umbriel.type = "noctalia/umbriel-companion:bar";
          };
        };
      };
      stylix.targets.noctalia.enable = true;
    };
}
