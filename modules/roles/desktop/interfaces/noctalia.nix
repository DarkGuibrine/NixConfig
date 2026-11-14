{ config, lib, ... }:
let
  inherit (config) desktop;
  isUmbriel = desktop == "umbriel";
  isNiri = desktop == "niri";
  isHyprland = desktop == "hyprland";
  isNoctaliaDesktop = builtins.elem desktop [
    "umbriel"
    "hyprland"
    "niri"
    "mango"
  ];
in
{
  roles.desktop = {
    nixos = lib.mkIf isNoctaliaDesktop (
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
      }
    );

    home = lib.mkIf isNoctaliaDesktop (
      {
        config,
        hostMonitor,
        inputs,
        pkgs,
        ...
      }:
      let
        lightColors = (config.stylix.base16.mkSchemeAttrs ../theme/tokyo-night-moon-light.yaml).withHashtag;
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

          # O módulo `stylix.targets.noctalia` gera apenas a variante `.dark`;
          # definimos `.light` para que `noctalia msg theme-mode-toggle` alterne de verdade.
          customPalettes.stylix.light = with lightColors; {
            mPrimary = base0D;
            mOnPrimary = base00;
            mSecondary = base0E;
            mOnSecondary = base00;
            mTertiary = base0C;
            mOnTertiary = base00;
            mError = base08;
            mOnError = base00;
            mSurface = base00;
            mOnSurface = base05;
            mHover = base0C;
            mOnHover = base00;
            mSurfaceVariant = base01;
            mOnSurfaceVariant = base04;
            mOutline = base03;
            mShadow = base00;

            terminal = {
              foreground = base05;
              background = base00;
              cursor = base05;
              cursorText = base00;
              selectionFg = base05;
              selectionBg = base02;
              normal = {
                black = base00;
                red = base08;
                green = base0B;
                yellow = base0A;
                blue = base0D;
                magenta = base0E;
                cyan = base0C;
                white = base05;
              };
              bright = {
                black = base03;
                red = base08;
                green = base0B;
                yellow = base0A;
                blue = base0D;
                magenta = base0E;
                cyan = base0C;
                white = base07;
              };
            };
          };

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
                # home_nextcloud = {
                #   type = "caldav";
                #   provider = "custom";
                #   server_url = "https://dav.${inventory.domain}/";
                #   username = "gui";
                # };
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
                "org.kde.dolphin"
                "dev.zed.Zed"
                "antigravity"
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

            lockscreen_widgets = {
              enabled = true;
              schema_version = 2;
              widget_order = [
                "lockscreen-login-box@${hostMonitor.name}"
                "lockscreen-clock@${hostMonitor.name}"
              ];
              grid = {
                cell_size = 16;
                major_interval = 4;
                visible = true;
              };
              widget = {
                "lockscreen-clock@${hostMonitor.name}" = {
                  type = "clock";
                  output = hostMonitor.name;
                  box_width = 0.0;
                  box_height = 0.0;
                  cx = hostMonitor.width / 2.0;
                  cy = 300.0;
                  placement_width = hostMonitor.width * 1.0;
                  placement_height = hostMonitor.height * 1.0;
                  rotation = 0.0;
                  settings = {
                    format = "{:%H:%M}";
                    background_opacity = 0.0;
                  };
                };
                "lockscreen-login-box@${hostMonitor.name}" = {
                  type = "login_box";
                  output = hostMonitor.name;
                  box_width = 810.0;
                  box_height = 196.0;
                  cx = hostMonitor.width / 2.0;
                  cy = hostMonitor.height - 182.0;
                  placement_width = hostMonitor.width * 1.0;
                  placement_height = hostMonitor.height * 1.0;
                  rotation = 0.0;
                  settings = {
                    background_color = "surface_container";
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
            };

            # O layer-shell `noctalia-backdrop` é exclusivo do overview do Niri;
            # desativá-lo nos demais compositors poupa VRAM e texturas em repouso.
            backdrop = {
              enabled = isNiri;
              blur_intensity = 0.5;
              tint_intensity = 0.3;
            };

            plugins.enabled = [
              "icefish/phone-connect"
              "noctalia/screen_recorder"
              "tadomika_ari/w-engine"
            ]
            ++ lib.optional isUmbriel "noctalia/umbriel-companion";

            plugin_settings = {
              "noctalia/screen_recorder" = {
                audio_codec = "aac";
                audio_source = "both";
                color_range = "full";
                directory = "${config.home.homeDirectory}/Vídeos";
                hide_inactive = true;
                replay_enabled = true;
                video_source = "focused";
              };
              "icefish/phone-connect" = {
                state_update_interval = 30;
                enable_charging_animation = true;
                show_device_name = false;
                battery_display = "hidden";
                language = "en";
                enable_clipboard_action = true;
                panel_placement = "attached";
              };
            };

            theme = {
              shell_mode = "follow";
              builtin = "Tokyo-Night";
              templates = {
                enable_builtin_templates = true;
                enable_community_templates = true;
                # Preferência estrita ao Stylix: tudo que possui módulo no Stylix
                # (gtk, qt/kde, kitty, btop, cava, bat, lazygit, starship, fzf, zed,
                # zen-browser, nixcord/discord, opencode, hyprland, niri…) fica no
                # Stylix; aqui entram apenas os apps instalados exclusivos do Noctalia.
                builtin_ids = lib.optional isUmbriel "umbriel";
                community_ids = [
                  "antigravity"
                  "fastfetch"
                  "heroiclauncher"
                  "papirus-icons"
                  "pear-desktop"
                  "prismlauncher"
                  "steam"
                  "telegram"
                  "thunderbird"
                ]
                ++ lib.optional isHyprland "hyprtoolkit";
                # `mango/apply.sh` upstream procura `source(-optional)?` com hífen em vez de
                # `source_optional` (underscore) e falha ao tentar `>>` no symlink somente-leitura
                # do Home Manager; renderizamos o template oficial direto via `templates.user`.
                user = lib.optionalAttrs (desktop == "mango") {
                  mango = {
                    input_path = "${inputs.noctalia}/assets/templates/mango/mango.conf";
                    output_path = "$XDG_CONFIG_HOME/mango/noctalia.conf";
                    post_hook = "mmsg dispatch reload_config 2>/dev/null || true";
                  };
                };
              };
            };

            wallpaper = {
              enabled = true;
              directory = "${config.home.homeDirectory}/Downloads/Fotos/Wallpaper";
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
                enabled = true;
                interval_seconds = 1800;
                order = "random";
                pause_on_fullscreen = true;
                recursive = true;
              };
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
      }
    );
  };
}
