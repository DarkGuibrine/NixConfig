{ config, lib, ... }:
let
  isUmbriel = config.desktop == "umbriel";
in
{
  roles.desktop = {
    nixos = lib.mkIf isUmbriel (
      { hostUser, inputs, ... }:
      {
        imports = [ inputs.umbriel.nixosModules.default ];

        programs.umbriel.enable = true;

        services = {
          displayManager.noctalia-greeter.settings.session.default = "umbriel";
          greetd.settings.initial_session = {
            command = "start-umbriel";
            user = hostUser;
          };
        };
      }
    );

    home = lib.mkIf isUmbriel (
      {
        config,
        hostMonitor,
        inputs,
        ...
      }:
      {
        imports = [ inputs.umbriel.homeModules.default ];

        programs.umbriel = {
          enable = true;
          settings = {
            # Caminho relativo a ~/.config/umbriel/config.toml para que o post-hook
            # `umbriel/apply.sh` do Noctalia reconheça a entrada sem tentar reescrever
            # o symlink somente-leitura do Nix store.
            include.optional.files = [ "noctalia.toml" ];

            general = {
              autostart = [ ];
              mod_key = "Alt";
              xwayland = true;
              xwayland_native_resolution = true;
              xwayland_primary_output = hostMonitor.name;
              show_cheatsheet = false;
              focus_on_activate = false;
              honor_restored_maximize = true;
            };

            scratchpad = [
              {
                name = "terminal";
                spawn_when_empty = "kitty --class scratchpad-terminal";
              }
              {
                name = "music";
                spawn_when_empty = "kitty --class scratchpad-music";
              }
            ];

            effects = {
              max_fps = 144;
              in_capture = false;
            };

            environment = {
              PROTON_ENABLE_WAYLAND = "1";
              DXVK_HDR = "1";
              ELECTRON_OZONE_PLATFORM_HINT = "auto";
              SDL_VIDEODRIVER = "wayland,x11";
            };

            workspaces = {
              back_and_forth = false;
              empty_above = false;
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
              windows_move.curve = "snappy";
              workspaces = {
                enabled = true;
                duration_ms = 250;
                curve = "easeout";
              };
              overview = {
                enabled = true;
                duration_ms = 300;
                curve = "easeout";
              };
              scratchpad = {
                enabled = true;
                dim = 0.5;
                blur = true;
              };
              border = {
                enabled = true;
                duration_ms = 200;
              };
              dim_unfocused.enabled = true;
              layers.enabled = true;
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
                action = "spawn noctalia msg panel-toggle launcher";
              };
            };

            layout = {
              mode = "scrolling";
              gap = 3;
              extent_presets = [
                0.333
                0.5
                0.667
              ];
              scrolling = {
                default_extent_fraction = 0.5;
                center_underfull_strip = true;
              };
            };

            output.${hostMonitor.name} = {
              inherit (hostMonitor) mode;
              scale = 1.0;
              focus_at_startup = true;
              vrr = "fullscreen";
              tearing = true;
              hdr = "auto";
              direct_scanout = true;
              bit_depth = 10;
              sdr_white = 203;
              workspaces = "dynamic";
              min_workspaces = 5;
            };

            input = {
              middle_click_paste = false;
              keyboard = {
                layout = "us";
                variant = "altgr-intl";
                repeat_rate = 30;
                repeat_delay = 500;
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
                theme = config.stylix.cursor.name;
                size = config.stylix.cursor.size;
                hardware_cursor = true;
                hide_when_typing = false;
                follows_focus = false;
              };
              focus.follows_mouse = false;
              drag_edge_scroll = {
                enabled = true;
                trigger_zone = 40;
                delay_ms = 100;
                max_speed = 2000.0;
              };
              # `[[input.device]]` é plano: sem subtabelas mouse/keyboard e sem numlock_toggle.
              device = [
                {
                  name = "Attack Shark X11";
                  accel_profile = "flat";
                  sensitivity = 0.0;
                  natural_scroll = false;
                }
                {
                  name = "Akko F75";
                  layout = "us";
                  variant = "altgr-intl";
                  repeat_rate = 35;
                  repeat_delay = 450;
                }
                {
                  name = "AT Translated Set 2 keyboard";
                  layout = "us";
                  variant = "altgr-intl";
                  repeat_rate = 30;
                  repeat_delay = 500;
                }
              ];
            };

            keybinds = {
              "Mod+T" = {
                action = "spawn kitty";
                repeat = false;
              };
              "Mod+Return" = {
                action = "spawn kitty";
                repeat = false;
              };
              "Mod+E" = {
                action = "spawn dolphin";
                repeat = false;
              };

              "Mod+D" = "spawn noctalia msg panel-toggle launcher";
              "Mod+S" = "spawn noctalia msg panel-toggle control-center";
              "Mod+Comma" = "spawn noctalia msg settings-toggle";
              "Mod+Tab" = "spawn noctalia msg window-switcher hold";
              "Mod+Shift+Tab" = "spawn noctalia msg window-switcher hold reverse";
              "Mod+V" = "spawn noctalia msg panel-toggle clipboard";
              "Mod+Shift+W" = "spawn noctalia msg panel-toggle wallpaper";
              "Mod+Shift+I" = "spawn noctalia msg panel-toggle emoji";
              "Mod+Shift+C" = "spawn noctalia msg panel-toggle calculator";

              "XF86AudioRaiseVolume" = {
                action = "spawn noctalia msg volume-up";
                allow_when_locked = true;
              };
              "XF86AudioLowerVolume" = {
                action = "spawn noctalia msg volume-down";
                allow_when_locked = true;
              };
              "XF86AudioMute" = {
                action = "spawn noctalia msg volume-mute";
                allow_when_locked = true;
                repeat = false;
              };
              "XF86AudioMicMute" = {
                action = "spawn noctalia msg mic-mute";
                allow_when_locked = true;
                repeat = false;
              };

              "XF86AudioPlay" = {
                action = "spawn noctalia msg media toggle";
                allow_when_locked = true;
                repeat = false;
              };
              "XF86AudioNext" = {
                action = "spawn noctalia msg media next";
                allow_when_locked = true;
              };
              "XF86AudioPrev" = {
                action = "spawn noctalia msg media previous";
                allow_when_locked = true;
              };
              "XF86AudioStop" = {
                action = "spawn noctalia msg media stop";
                allow_when_locked = true;
                repeat = false;
              };

              "XF86MonBrightnessUp" = {
                action = "spawn noctalia msg brightness-up";
                allow_when_locked = true;
              };
              "XF86MonBrightnessDown" = {
                action = "spawn noctalia msg brightness-down";
                allow_when_locked = true;
              };

              "Mod+Shift+S" = {
                action = "submap screenshot";
                repeat = false;
              };
              "submap[screenshot],r" = {
                action = "spawn noctalia msg screenshot-region";
                submap = "reset";
              };
              "submap[screenshot],f" = {
                action = "spawn noctalia msg screenshot-fullscreen";
                submap = "reset";
              };
              "submap[screenshot],w" = {
                action = "spawn noctalia msg screenshot-window";
                submap = "reset";
              };
              "submap[screenshot],a" = {
                action = "spawn noctalia msg screenshot-annotate";
                submap = "reset";
              };
              "submap[screenshot],d" = {
                action = "spawn noctalia msg annotate";
                submap = "reset";
              };
              "submap[screenshot],Escape" = "submap reset";
              "Print" = "spawn noctalia msg screenshot-region";
              "Shift+Print" = "spawn noctalia msg screenshot-fullscreen";

              "Mod+F9" = "spawn noctalia msg plugin noctalia/screen_recorder:service all toggle";
              "Mod+Ctrl+R" = "spawn noctalia msg plugin noctalia/screen_recorder:service all replay-toggle";
              "Mod+Ctrl+Shift+R" = "spawn noctalia msg plugin noctalia/screen_recorder:service all replay-save";

              "Mod+N" = "spawn noctalia msg notification-dnd-toggle";
              "Mod+Shift+T" = "spawn noctalia msg theme-mode-toggle";

              "Mod+Shift+N" = "spawn noctalia msg nightlight-toggle";
              "Mod+Shift+X" = "spawn noctalia msg caffeine-toggle";
              "Mod+P" = "spawn noctalia msg power-cycle";
              "Mod+Shift+O" = "dpms-off";

              "Mod+Q" = {
                action = "window-close";
                repeat = false;
              };
              "Mod+Escape" = "session-quit";
              "Mod+Shift+Escape" = {
                action = "shortcuts-inhibit-toggle";
                allow_when_inhibited = true;
                repeat = false;
              };
              "Mod+Shift+L" = "spawn noctalia msg session lock";
              "Mod+F11" = {
                action = "window-toggle-fullscreen";
                repeat = false;
              };
              "Mod+F" = {
                action = "window-toggle-maximize";
                repeat = false;
              };
              "Mod+M" = {
                action = "window-toggle-maximize-to-edges";
                repeat = false;
              };
              "Mod+G" = {
                action = "window-toggle-floating";
                repeat = false;
              };
              "Mod+Shift+G" = {
                action = "window-focus-switch-floating";
                repeat = false;
              };
              "Mod+Shift+P" = {
                action = "window-toggle-pinned";
                repeat = false;
              };
              "Mod+W" = {
                action = "column-toggle-tabbed";
                repeat = false;
              };
              "Mod+Ctrl+Up" = "column-focus-tab-previous";
              "Mod+Ctrl+Down" = "column-focus-tab-next";
              "Mod+Ctrl+Right" = "window-swap-next";
              "Mod+Ctrl+Left" = "window-swap-previous";
              "Mod+Shift+Space" = {
                action = "window-move-to-scratchpad terminal";
                repeat = false;
              };
              "Mod+Space" = "scratchpad-toggle terminal";
              "Mod+Shift+M" = "scratchpad-toggle music";
              # Com scratchpads nomeados, toda ação precisa do argumento com o nome
              "Mod+Ctrl+Space" = {
                action = "window-restore-from-scratchpad terminal";
                repeat = false;
              };
              "Mod+Ctrl+Tab" = "scratchpad-focus-next terminal";
              "Mod+C" = "window-center";
              "Mod+R" = "workspace-set-layout toggle";
              "Mod+Ctrl+1" = "workspace-set-layout scrolling";
              "Mod+Ctrl+2" = "workspace-set-layout dwindle";
              "Mod+Ctrl+3" = "workspace-set-layout master";
              "Mod+Shift+E" = "config-reload";

              "Mod+Minus" = "window-set-primary-extent 0.5";
              "Mod+Plus" = "window-set-primary-extent 1.0";
              "Mod+BracketRight" = "window-set-primary-extent 0.75";
              "Mod+BracketLeft" = "window-set-primary-extent 0.25";
              "Mod+Shift+Y" = "window-cycle-primary-extent";
              "Mod+Ctrl+Y" = "window-cycle-secondary-extent";
              "Mod+Ctrl+Shift+Y" = "window-cycle-secondary-extent-back";

              "Mod+Left" = "window-focus-left";
              "Mod+Right" = "window-focus-right";
              "Mod+Up" = "window-focus-up";
              "Mod+Down" = "window-focus-down";
              "Mod+H" = "window-focus-left";
              "Mod+L" = "window-focus-right";
              "Mod+K" = "window-focus-up";
              "Mod+J" = "window-focus-down";
              "SUPER+Left" = "window-focus-left";
              "SUPER+Right" = "window-focus-right";
              "SUPER+Up" = "window-focus-up";
              "SUPER+Down" = "window-focus-down";
              "Mod+Home" = "window-focus-next";
              "Mod+Grave" = "window-focus-last";
              "Mod+BackSpace" = "window-consume-or-expel-left";
              "Mod+WheelUp" = "window-focus-left";
              "Mod+WheelDown" = "window-focus-right";
              "Mod+Shift+WheelUp" = "column-move-left";
              "Mod+Shift+WheelDown" = "column-move-right";
              "Mod+MouseMiddle" = {
                action = "overview-toggle";
                repeat = false;
              };

              "Mod+Shift+Left" = "column-move-left";
              "Mod+Shift+Right" = "column-move-right";
              "Mod+Shift+Up" = "window-move-up";
              "Mod+Shift+Down" = "window-move-down";
              "SUPER+Shift+Left" = "column-move-left";
              "SUPER+Shift+Right" = "column-move-right";
              "SUPER+Shift+Up" = "window-move-up";
              "SUPER+Shift+Down" = "window-move-down";
              "Mod+Shift+Home" = "column-move-to-first";
              "Mod+Shift+End" = "column-move-to-last";

              "Mod+1" = "workspace-switch 1";
              "Mod+2" = "workspace-switch 2";
              "Mod+3" = "workspace-switch 3";
              "Mod+4" = "workspace-switch 4";
              "Mod+5" = "workspace-switch 5";
              "Mod+6" = "workspace-switch 6";
              "Mod+7" = "workspace-switch 7";
              "Mod+8" = "workspace-switch 8";
              "Mod+9" = "workspace-switch 9";
              "Mod+Shift+1" = "window-move-to-workspace 1";
              "Mod+Shift+2" = "window-move-to-workspace 2";
              "Mod+Shift+3" = "window-move-to-workspace 3";
              "Mod+Shift+4" = "window-move-to-workspace 4";
              "Mod+Shift+5" = "window-move-to-workspace 5";
              "Mod+Shift+6" = "window-move-to-workspace 6";
              "Mod+Shift+7" = "window-move-to-workspace 7";
              "Mod+Shift+8" = "window-move-to-workspace 8";
              "Mod+Shift+9" = "window-move-to-workspace 9";
              "Mod+Page_Down" = "workspace-next";
              "Mod+Page_Up" = "workspace-previous";
              "Mod+0" = "workspace-focus-last";

              "Mod+O" = {
                action = "overview-toggle";
                repeat = false;
              };
              "Mod+Shift+Slash" = "cheatsheet-toggle";
            };

            window_rule = [
              {
                match.app_id = "^scratchpad-terminal$";
                default_scratchpad = "terminal";
              }
              {
                match.app_id = "^scratchpad-music$";
                default_scratchpad = "music";
              }

              {
                blur = true;
                blur_optimized = true;
              }

              {
                match.app_id = "^(steam_app_[0-9]+|gamescope)$";
                tearing = true;
                vrr = "always";
                confine_pointer = true;
              }
              {
                match.content_type = "game";
                vrr = "always";
                default_fullscreen = true;
                confine_pointer = true;
              }
              {
                match.xdg_tag = "^proton-game$";
                default_fullscreen = true;
              }
              {
                match.app_id = "^(com\\.obsproject\\.Studio|discord|vesktop|equibop)$";
                background_render = true;
              }
              {
                match.app_id = "^(\\.virt-manager-wrapped|virt-manager)$";
                allow_shortcuts_inhibit = false;
              }
              {
                match.app_id = "^(Emulator|zenity|xdg-desktop-portal|org\\.pulseaudio\\.pavucontrol)$";
                default_floating = true;
              }
              {
                match.title = "^(Open File|Select|Choose a wallpaper|Open Folder|Save As|Library|Choose Where to Download|File Operation Progress|Rename|Copy Files|Move Files|Search Files)";
                default_floating = true;
              }
              {
                match.title = "^(Picture-in-Picture|Picture in picture)$";
                default_floating = true;
                default_maximize = false;
                default_position = {
                  x = 20;
                  y = 20;
                  anchor = "bottom_right";
                };
              }
              {
                match.app_id = "^(steam.*|com\\.heroicgameslauncher\\.hgl|lutris|com\\.usebottles\\.bottles|retroarch)$";
                default_workspace = 2;
              }
              {
                match.app_id = "^(steam_proton|steam_app.*|com\\.heroicgameslauncher\\.hgl|lutris|com\\.usebottles\\.bottles|retroarch)$";
                default_fullscreen = true;
              }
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
              {
                match.is_cast_target = true;
                border_color_focused = "#${config.lib.stylix.colors.base0B}FF";
                border_color_unfocused = "#${config.lib.stylix.colors.base0B}FF";
              }
              {
                match.app_id = "^dev\\.noctalia\\.Noctalia$";
                default_floating = true;
                default_floating_size_px = {
                  width = 1020;
                  height = 900;
                };
                blur_popups = false;
              }
              {
                match.app_id = "^dev\\.noctalia\\.UmbrielSharePicker$";
                default_floating = true;
                default_floating_size_px = {
                  width = 800;
                  height = 600;
                };
                default_position = {
                  x = 32;
                  y = 32;
                  anchor = "bottom_right";
                };
              }
              {
                match.app_id = "^dev\\.lemmy\\.swash$";
                default_floating = true;
                default_floating_size_px = {
                  width = 1000;
                  height = 900;
                };
              }
            ];

            # Barra e desktop-widgets ficam sobre o papel de parede e mantêm o blur
            # cacheado (`blur_optimized = true` padrão); apenas superfícies flutuantes
            # sobre janelas usam blur em tempo real (`blur_optimized = false`).
            layer_rule = [
              {
                match.namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd|window-switcher|desktop-widget-[^\"]*)$";
                blur = true;
                blur_ignore_alpha = 0.5;
                blur_popups = true;
              }
              {
                match.namespace = "^noctalia-(notification|dock|panel|attached-panel|osd|window-switcher)$";
                blur_optimized = false;
              }
              {
                match.namespace = "^wob$";
                blur = true;
                blur_optimized = true;
              }
              {
                match.namespace = "^waybar$";
                blur = true;
                blur_ignore_alpha = 0.3;
              }
            ];
          };
        };
      }
    );
  };
}
