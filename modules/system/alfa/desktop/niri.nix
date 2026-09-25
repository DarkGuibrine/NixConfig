{ config, lib, ... }:
{
  flake-file.inputs.niri.url = "git+https://codeberg.org/BANanaD3V/niri-nix";

  hosts.Alfa.nixos = lib.mkIf (config.desktop == "niri") (
    { inputs, pkgs, ... }:
    {
      imports = [
        inputs.niri.nixosModules.niri-nix
        inputs.noctalia-greeter.nixosModules.default
      ];

      nixpkgs.overlays = [ inputs.niri.overlays.niri-nix ];
      programs.niri = {
        enable = true;
        package = pkgs.niri-unstable;
        useNautilus = true;
        withUWSM = false;
        withXDG = true;
      };

      services.dbus.enable = true;
      security.polkit.enable = true;
      programs.xwayland.enable = true;
      programs.kdeconnect.enable = true;

      environment.systemPackages = with pkgs; [
        dgop
      ];

      xdg.portal = {
        extraPortals = [
          pkgs.xdg-desktop-portal-wlr
        ];
        config.common = {
          default = "*";
          "org.freedesktop.impl.portal.FileChooser" = "gtk";
        };
      };

      services.displayManager.noctalia-greeter = {
        enable = true;
        settings = {
          session.default = "niri";
          keyboard.layout = "us";
        };
      };

      services.greetd = {
        settings = {
          initial_session = {
            command = "niri-session";
            user = "gui";
          };
        };
      };
    }
  );

  hosts.Alfa.home = lib.mkIf (config.desktop == "niri") (
    {
      config,
      inputs,
      pkgs,
      ...
    }:
    {
      programs.noctalia.enable = true;

      wayland.windowManager.niri = {
        enable = true;
        package = pkgs.niri-unstable;
        settings = {
          prefer-no-csd = [ ];
          environment."NIXOS_OZONE_WL" = "1";
          cursor = {
            xcursor-theme = "default";
            xcursor-size = 24;
          };
          hotkey-overlay = {
            skip-at-startup = [ ];
          };
          clipboard = {
            disable-primary = [ ];
          };
          blur = {
            passes = 3;
            offset = 3.0;
            noise = 0.02;
            saturation = 1.5;
          };
          layout = {
            gaps = 2;
            background-color = "#${config.lib.stylix.colors.base00}";
            border = {
              off = [ ];
            };
            focus-ring = {
              width = 1;
              active-color = "#${config.lib.stylix.colors.base0D}";
              inactive-color = "#${config.lib.stylix.colors.base02}";
            };
            preset-column-widths._children = [
              { proportion = 0.33333; }
              { proportion = 0.5; }
              { proportion = 0.66667; }
              { fixed = 1280; }
            ];
            default-column-width = {
              proportion = 0.5;
            };
            always-center-single-column = [ ];
            insert-hint.color = "#${config.lib.stylix.colors.base0D}80";
            tab-indicator = {
              hide-when-single-tab = [ ];
              place-within-column = [ ];
            };
            shadow = {
              softness = 30;
              spread = 5;
              offset._props = {
                x = 0;
                y = 5;
              };
              color = "#00000070";
            };
          };
          input = {
            mouse = {
              accel-speed = 0.2;
              accel-profile = "flat";
              scroll-factor = 1.0;
            };
            mod-key = "Alt";
            mod-key-nested = "Alt";
          };
          binds = {
            "Mod+T" = {
              spawn = [ "kitty" ];
            };
            "Mod+E" = {
              spawn = [ "dolphin" ];
            };

            "Mod+D" = {
              spawn-sh = "noctalia msg panel-toggle launcher";
            };
            "Mod+S" = {
              spawn-sh = "noctalia msg panel-toggle control-center";
            };
            "Mod+Comma" = {
              spawn-sh = "noctalia msg settings-toggle";
            };
            "Mod+Tab" = {
              spawn-sh = "noctalia msg window-switcher";
            };
            "Mod+V" = {
              spawn-sh = "noctalia msg panel-toggle clipboard";
            };

            "XF86AudioRaiseVolume" = {
              _props."allow-when-locked" = true;
              spawn-sh = "noctalia msg volume-up";
            };
            "XF86AudioLowerVolume" = {
              _props."allow-when-locked" = true;
              spawn-sh = "noctalia msg volume-down";
            };
            "XF86AudioMute" = {
              _props."allow-when-locked" = true;
              spawn-sh = "noctalia msg volume-mute";
            };
            "XF86AudioMicMute" = {
              _props."allow-when-locked" = true;
              spawn-sh = "noctalia msg mic-mute";
            };
            "XF86MonBrightnessUp" = {
              _props."allow-when-locked" = true;
              spawn-sh = "noctalia msg brightness-up";
            };
            "XF86MonBrightnessDown" = {
              _props."allow-when-locked" = true;
              spawn-sh = "noctalia msg brightness-down";
            };

            "XF86AudioPlay" = {
              _props."allow-when-locked" = true;
              spawn-sh = "noctalia msg media toggle";
            };
            "XF86AudioNext" = {
              _props."allow-when-locked" = true;
              spawn-sh = "noctalia msg media next";
            };
            "XF86AudioPrev" = {
              _props."allow-when-locked" = true;
              spawn-sh = "noctalia msg media previous";
            };
            "XF86AudioStop" = {
              _props."allow-when-locked" = true;
              spawn-sh = "noctalia msg media stop";
            };

            "Print" = {
              spawn-sh = "noctalia msg screenshot-region";
            };
            "Shift+Print" = {
              spawn-sh = "noctalia msg screenshot-fullscreen";
            };

            "Mod+F9" = {
              spawn-sh = "noctalia msg plugin noctalia/screen_recorder:service all toggle";
            };
            "Mod+Ctrl+R" = {
              spawn-sh = "noctalia msg plugin noctalia/screen_recorder:service all replay-toggle";
            };
            "Mod+Ctrl+Shift+R" = {
              spawn-sh = "noctalia msg plugin noctalia/screen_recorder:service all replay-save";
            };

            "Mod+N" = {
              spawn-sh = "noctalia msg notification-dnd-toggle";
            };
            "Mod+Shift+T" = {
              spawn-sh = "noctalia msg theme-mode-toggle";
            };

            "Mod+Shift+C" = {
              spawn-sh = "noctalia msg caffeine-toggle";
            };
            "Mod+Shift+N" = {
              spawn-sh = "noctalia msg nightlight-toggle";
            };
            "Mod+P" = {
              spawn-sh = "noctalia msg power-cycle";
            };

            "Mod+Q" = {
              close-window = [ ];
            };
            "Mod+F" = {
              maximize-column = [ ];
            };
            "Mod+M" = {
              toggle-window-floating = [ ];
            };
            "Mod+Shift+Space" = {
              switch-focus-between-floating-and-tiling = [ ];
            };
            "Mod+C" = {
              center-column = [ ];
            };
            "Mod+W" = {
              toggle-column-tabbed-display = [ ];
            };
            "Mod+Shift+W" = {
              set-column-display = "normal";
            };

            "Mod+Minus" = {
              set-column-width = "50%";
            };
            "Mod+Plus" = {
              set-column-width = "100%";
            };
            "Mod+BracketRight" = {
              set-column-width = "75%";
            };
            "Mod+BracketLeft" = {
              set-column-width = "25%";
            };
            "Mod+Shift+R" = {
              switch-preset-column-width = [ ];
            };

            "Mod+Shift+Q" = {
              quit = [ ];
            };
            "Mod+Shift+E" = {
              spawn-sh = "niri msg action load-config-file";
            };

            "Mod+Left" = {
              focus-column-left = [ ];
            };
            "Mod+Right" = {
              focus-column-right = [ ];
            };
            "Mod+Up" = {
              focus-window-up = [ ];
            };
            "Mod+Down" = {
              focus-window-down = [ ];
            };
            "Mod+Home" = {
              focus-column-first = [ ];
            };
            "Mod+End" = {
              focus-column-last = [ ];
            };

            "Mod+Shift+Left" = {
              move-column-left = [ ];
            };
            "Mod+Shift+Right" = {
              move-column-right = [ ];
            };
            "Mod+Shift+Up" = {
              move-window-up = [ ];
            };
            "Mod+Shift+Down" = {
              move-window-down = [ ];
            };

            "Mod+1" = {
              focus-workspace = 1;
            };
            "Mod+2" = {
              focus-workspace = 2;
            };
            "Mod+3" = {
              focus-workspace = 3;
            };
            "Mod+4" = {
              focus-workspace = 4;
            };
            "Mod+5" = {
              focus-workspace = 5;
            };
            "Mod+6" = {
              focus-workspace = 6;
            };
            "Mod+7" = {
              focus-workspace = 7;
            };
            "Mod+8" = {
              focus-workspace = 8;
            };
            "Mod+9" = {
              focus-workspace = 9;
            };
            "Mod+Shift+1" = {
              move-column-to-workspace = 1;
            };
            "Mod+Shift+2" = {
              move-column-to-workspace = 2;
            };
            "Mod+Shift+3" = {
              move-column-to-workspace = 3;
            };
            "Mod+Shift+4" = {
              move-column-to-workspace = 4;
            };
            "Mod+Shift+5" = {
              move-column-to-workspace = 5;
            };
            "Mod+Shift+6" = {
              move-column-to-workspace = 6;
            };
            "Mod+Shift+7" = {
              move-column-to-workspace = 7;
            };
            "Mod+Shift+8" = {
              move-column-to-workspace = 8;
            };
            "Mod+Shift+9" = {
              move-column-to-workspace = 9;
            };
            "Mod+Page_Down" = {
              focus-workspace-down = [ ];
            };
            "Mod+Page_Up" = {
              focus-workspace-up = [ ];
            };
            "Mod+Ctrl+Down" = {
              move-column-to-workspace-down = [ ];
            };
            "Mod+Ctrl+Up" = {
              move-column-to-workspace-up = [ ];
            };

            "Mod+Shift+Slash" = {
              show-hotkey-overlay = [ ];
            };
            "Mod+R" = {
              toggle-overview = [ ];
            };
            "Mod+Shift+S" = {
              spawn-sh = "noctalia msg screenshot";
            };
          };
          animations = {
            "window-open" = {
              duration-ms = 200;
              curve = "ease-out-cubic";
            };
            "window-close" = {
              duration-ms = 200;
              curve = "ease-out-cubic";
            };
            "window-movement" = {
              duration-ms = 150;
              curve = "ease-out-cubic";
            };
            "workspace-switch" = {
              duration-ms = 150;
              curve = "ease-out-cubic";
            };
            "horizontal-view-movement" = {
              duration-ms = 150;
              curve = "ease-out-cubic";
            };
            "window-resize" = {
              duration-ms = 150;
              curve = "ease-out-cubic";
            };
            "overview-open-close" = {
              spring._props = {
                damping-ratio = 1.0;
                stiffness = 800;
                epsilon = 0.0001;
              };
            };
            "screenshot-ui-open" = {
              duration-ms = 200;
              curve = "ease-out-quad";
            };
            "config-notification-open-close" = {
              spring._props = {
                damping-ratio = 0.6;
                stiffness = 1000;
                epsilon = 0.001;
              };
            };
          };
          spawn-at-startup = [
            [ "noctalia" ]
          ];
          window-rule = [
            {
              geometry-corner-radius = [
                1.0
                1.0
                1.0
                1.0
              ];
              clip-to-geometry = true;
              background-effect = {
                blur = true;
              };
            }
            {
              match._props."app-id"._raw = ''r#"^dev\.noctalia\.Noctalia$"#'';
              open-floating = true;
              default-column-width = {
                fixed = 1080;
              };
              default-window-height = {
                fixed = 920;
              };
            }
            {
              match._props."app-id"._raw = ''r#"^(app\.zen|zen)"#'';
              default-column-width = {
                proportion = 0.5;
              };
            }
            {
              match._props."app-id"._raw = ''r#"^(org\.equibop|equibop)"#'';
              default-column-width = {
                proportion = 0.5;
              };
            }
            {
              match._props."app-id"._raw = ''r#"^mpv$"#'';
              variable-refresh-rate = true;
            }
            {
              match._props."app-id"._raw = ''r#"^steam$"#'';
              match._props.title._raw = ''r#"^notificationtoasts_\d+_desktop$"#'';
              default-floating-position = {
                _props = {
                  x = 10;
                  y = 10;
                  relative-to = "bottom-right";
                };
              };
            }
            {
              match._props."is-window-cast-target" = true;
              focus-ring = {
                active-color = "#f38ba8";
                inactive-color = "#7d0d2d";
              };
            }
          ];
          layer-rule = [
            {
              match._props.namespace._raw = ''r#"^noctalia-backdrop"#'';
              place-within-backdrop = true;
            }
            {
              match._props.namespace._raw = ''r#"^noctalia"#'';
            }
          ];
          debug = {
            "honor-xdg-activation-with-invalid-serial" = [ ];
          };
          output = [
            {
              _args = [ "DP-1" ];
              mode = "1920x1080@143.981000";
              scale = 1.0;
              focus-at-startup = [ ];
              variable-refresh-rate._props."on-demand" = true;
            }
          ];
        };
      };

      imports = [
        inputs.niri.homeModules.niri-nix
        inputs.niri.homeModules.stylix
      ];
    }
  );
}
