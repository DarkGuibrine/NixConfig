{ config, lib, ... }:
{
  hosts.Alfa.nixos = lib.mkIf (config.desktop == "hyprland") (
    {
      config,
      inputs,
      pkgs,
      ...
    }:
    {
      imports = [
        inputs.noctalia-greeter.nixosModules.default
      ];

      programs.hyprland = {
        enable = true;
        package = pkgs.hyprland;
        withUWSM = true;
        xwayland.enable = true;
      };

      xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];

      xdg.portal.config.common."org.freedesktop.impl.portal.FileChooser" = "gtk";
      xdg.portal.config.hyprland."org.freedesktop.impl.portal.ScreenCast" = "hyprland";

      services.dbus.enable = true;
      security.polkit.enable = true;
      programs.xwayland.enable = true;
      programs.kdeconnect.enable = true;

      services.gnome.gnome-keyring.enable = true;
      security.pam.services.greetd.enableGnomeKeyring = true;
      programs.seahorse.enable = true;

      environment.systemPackages = with pkgs; [
        dgop
      ];

      services.displayManager.noctalia-greeter = {
        enable = true;
        settings = {
          session.default = "hyprland";
          user.default = "gui";
          keyboard.layout = "us";
          appearance = {
            theme_mode = "dark";
            font_family = config.stylix.fonts.sansSerif.name;
            wallpaper = {
              path = "${config.stylix.image}";
              fill_mode = "crop";
            };
          };
        };
      };

      services.greetd.settings.initial_session = {
        command = "uwsm start hyprland";
        user = "gui";
      };
    }
  );

  hosts.Alfa.home = lib.mkIf (config.desktop == "hyprland") (
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      home.sessionVariables = {
        NIXOS_OZONE_WL = "1";
        TERMINAL = "kitty";
        HYPRCURSOR_SIZE = "24";
        PROTON_ENABLE_WAYLAND = "1";
        DXVK_HDR = "1";
        ELECTRON_OZONE_PLATFORM_HINT = "auto";
        SDL_VIDEODRIVER = "wayland";
      };

      xdg.configFile."uwsm/env".source =
        "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh";

      wayland.windowManager.hyprland = {
        enable = true;
        package = pkgs.hyprland;
        configType = "lua";
        systemd.enable = false;
        xwayland.enable = true;
        settings =
          let
            dsp = expr: lib.generators.mkLuaInline expr;
            exec = cmd: dsp "hl.dsp.exec_cmd(${lib.generators.toLua { } cmd})";
            bind = keys: fn: {
              _args = [
                keys
                fn
              ];
            };
            bindOpts = keys: fn: opts: {
              _args = [
                keys
                fn
                opts
              ];
            };
            locked = {
              locked = true;
            };
            lockedRepeat = {
              locked = true;
              repeating = true;
            };
          in
          {
            config = {
              general = {
                layout = "scrolling";
                gaps_in = 3;
                gaps_out = 3;
                border_size = 2;
                "col.inactive_border" = lib.mkForce "rgb(${config.lib.stylix.colors.base02})";
                "col.active_border" = lib.mkForce "rgb(${config.lib.stylix.colors.base0D})";
                allow_tearing = true;
              };
              scrolling = {
                column_width = 0.5;
                explicit_column_widths = "0.333, 0.5, 0.667, 1.0";
                focus_fit_method = 1;
                follow_focus = true;
                follow_min_visible = 0.4;
                fullscreen_on_one_column = true;
                wrap_focus = false;
                wrap_swapcol = true;
              };
              decoration = {
                rounding = 5;
                active_opacity = 1.0;
                inactive_opacity = 1.0;
                blur = {
                  enabled = true;
                  size = 5;
                  passes = 3;
                  noise = 0.02;
                  brightness = 0.9;
                  contrast = 0.9;
                  vibrancy = 0.1;
                };
                shadow = {
                  enabled = true;
                  range = 10;
                  offset = "2 2";
                };
              };
              animations.enabled = true;
              input = {
                kb_layout = "us";
                kb_variant = "altgr-intl";
                repeat_rate = 25;
                repeat_delay = 600;
                numlock_by_default = true;
                follow_mouse = 0;
                accel_profile = "flat";
                sensitivity = 0.0;
                touchpad = {
                  tap_to_click = true;
                  natural_scroll = true;
                };
              };
              misc = {
                middle_click_paste = false;
                focus_on_activate = false;
                disable_hyprland_logo = true;
              };
            };

            monitor = [
              {
                output = "DP-1";
                mode = "1920x1080@143.98";
                position = "auto";
                scale = "1";
                vrr = 2;
              }
            ];

            on = [
              {
                _args = [
                  "hyprland.start"
                  (dsp "function() hl.exec_cmd(\"noctalia\") end")
                ];
              }
            ];

            bind = [
              (bind "ALT + T" (exec "kitty"))
              (bind "ALT + Return" (exec "kitty"))
              (bind "ALT + E" (exec "dolphin"))

              (bind "ALT + D" (exec "noctalia msg panel-toggle launcher"))
              (bind "ALT + S" (exec "noctalia msg panel-toggle control-center"))
              (bind "ALT + comma" (exec "noctalia msg settings-toggle"))
              (bind "ALT + Tab" (exec "noctalia msg window-switcher"))
              (bind "ALT + V" (exec "noctalia msg panel-toggle clipboard"))

              (bindOpts "XF86AudioRaiseVolume" (exec "noctalia msg volume-up") lockedRepeat)
              (bindOpts "XF86AudioLowerVolume" (exec "noctalia msg volume-down") lockedRepeat)
              (bindOpts "XF86AudioMute" (exec "noctalia msg volume-mute") locked)
              (bindOpts "XF86AudioMicMute" (exec "noctalia msg mic-mute") locked)
              (bindOpts "XF86AudioPlay" (exec "noctalia msg media toggle") locked)
              (bindOpts "XF86AudioNext" (exec "noctalia msg media next") locked)
              (bindOpts "XF86AudioPrev" (exec "noctalia msg media previous") locked)
              (bindOpts "XF86AudioStop" (exec "noctalia msg media stop") locked)
              (bindOpts "XF86MonBrightnessUp" (exec "noctalia msg brightness-up") locked)
              (bindOpts "XF86MonBrightnessDown" (exec "noctalia msg brightness-down") locked)

              (bind "ALT + F9" (exec "noctalia msg plugin noctalia/screen_recorder:service all toggle"))
              (bind "ALT + CTRL + R" (
                exec "noctalia msg plugin noctalia/screen_recorder:service all replay-toggle"
              ))
              (bind "ALT + CTRL + SHIFT + R" (
                exec "noctalia msg plugin noctalia/screen_recorder:service all replay-save"
              ))

              (bind "ALT + N" (exec "noctalia msg notification-dnd-toggle"))
              (bind "ALT + SHIFT + T" (exec "noctalia msg theme-mode-toggle"))

              (bind "ALT + SHIFT + C" (exec "noctalia msg caffeine-toggle"))
              (bind "ALT + SHIFT + N" (exec "noctalia msg nightlight-toggle"))
              (bind "ALT + P" (exec "noctalia msg power-cycle"))
              (bind "ALT + SHIFT + O" (dsp "hl.dsp.dpms({ action = \"off\" })"))

              (bind "ALT + Q" (dsp "hl.dsp.window.close()"))
              (bind "ALT + SHIFT + Q" (dsp "hl.dsp.exit()"))
              (bind "ALT + Escape" (dsp "hl.dsp.exit()"))
              (bind "ALT + SHIFT + L" (exec "noctalia msg session lock"))
              (bind "ALT + F11" (dsp "hl.dsp.window.fullscreen({ mode = \"fullscreen\" })"))
              (bind "ALT + F" (dsp "hl.dsp.window.fullscreen({ mode = \"maximized\" })"))
              (bind "ALT + M" (dsp "hl.dsp.window.float()"))
              (bind "ALT + SHIFT + P" (dsp "hl.dsp.window.pin()"))
              (bind "ALT + C" (dsp "hl.dsp.window.center()"))
              (bind "ALT + R" (dsp "hl.dsp.layout(\"promote\")"))
              (bind "ALT + SHIFT + E" (exec "hyprctl reload"))

              (bind "ALT + left" (dsp "hl.dsp.layout(\"focus l\")"))
              (bind "ALT + right" (dsp "hl.dsp.layout(\"focus r\")"))
              (bind "ALT + up" (dsp "hl.dsp.layout(\"focus u\")"))
              (bind "ALT + down" (dsp "hl.dsp.layout(\"focus d\")"))
              (bind "ALT + Home" (dsp "hl.dsp.layout(\"focus l\")"))
              (bind "ALT + mouse_up" (dsp "hl.dsp.layout(\"focus l\")"))
              (bind "ALT + mouse_down" (dsp "hl.dsp.layout(\"focus r\")"))

              (bind "ALT + SHIFT + left" (dsp "hl.dsp.layout(\"swapcol l\")"))
              (bind "ALT + SHIFT + right" (dsp "hl.dsp.layout(\"swapcol r\")"))
              (bind "ALT + SHIFT + up" (dsp "hl.dsp.window.move({ direction = \"up\" })"))
              (bind "ALT + SHIFT + down" (dsp "hl.dsp.window.move({ direction = \"down\" })"))
              (bind "ALT + SHIFT + mouse_up" (dsp "hl.dsp.layout(\"swapcol l\")"))
              (bind "ALT + SHIFT + mouse_down" (dsp "hl.dsp.layout(\"swapcol r\")"))
              (bind "ALT + minus" (dsp "hl.dsp.layout(\"colresize 0.5\")"))
              (bind "ALT + plus" (dsp "hl.dsp.layout(\"colresize 1.0\")"))
              (bind "ALT + bracketright" (dsp "hl.dsp.layout(\"colresize 0.75\")"))
              (bind "ALT + bracketleft" (dsp "hl.dsp.layout(\"colresize 0.25\")"))
              (bind "ALT + SHIFT + R" (dsp "hl.dsp.layout(\"colresize +conf\")"))

              (bind "ALT + Space" (dsp "hl.dsp.workspace.toggle_special(\"special\")"))
              (bind "ALT + SHIFT + Space" (dsp "hl.dsp.window.move({ workspace = \"special\" })"))

              (bind "ALT + SHIFT + S" (dsp "hl.dsp.submap(\"screenshot\")"))
              (bind "Print" (exec "noctalia msg screenshot-region"))
              (bind "SHIFT + Print" (exec "noctalia msg screenshot-fullscreen"))

              (bind "ALT + O" (exec "noctalia msg window-switcher"))

              (bindOpts "ALT + mouse:272" (dsp "hl.dsp.window.drag()") { drag = true; })
              (bindOpts "ALT + mouse:273" (dsp "hl.dsp.window.resize()") { drag = true; })
            ]
            ++ builtins.concatLists (
              builtins.genList (
                i:
                let
                  ws = toString (i + 1);
                in
                [
                  (bind "ALT + ${ws}" (dsp "hl.dsp.focus({ workspace = \"${ws}\" })"))
                  (bind "ALT + SHIFT + ${ws}" (dsp "hl.dsp.window.move({ workspace = \"${ws}\" })"))
                ]
              ) 9
            )
            ++ [
              (bind "ALT + Page_Down" (dsp "hl.dsp.focus({ workspace = \"+1\" })"))
              (bind "ALT + Page_Up" (dsp "hl.dsp.focus({ workspace = \"-1\" })"))
              (bind "ALT + 0" (dsp "hl.dsp.focus({ workspace = \"previous\" })"))
              (bind "ALT + CTRL + up" (dsp "hl.dsp.window.move({ workspace = \"-1\" })"))
              (bind "ALT + CTRL + down" (dsp "hl.dsp.window.move({ workspace = \"+1\" })"))
            ];

            window_rule = [
              {
                name = "games-ws";
                match.class = "^(steam.*|com\\.heroicgameslauncher\\.hgl|lutris|com\\.usebottles\\.bottles|retroarch)$";
                workspace = "2 silent";
              }
              {
                name = "games-fs";
                match.class = "^(steam_proton|steam_app.*|com\\.heroicgameslauncher\\.hgl|lutris|com\\.usebottles\\.bottles|retroarch)$";
                fullscreen = true;
              }
              {
                name = "games-tearing";
                match.class = "^(steam_app_[0-9]+|gamescope)$";
                immediate = true;
              }
              {
                name = "utils-float";
                match.class = "^(Emulator|zenity|xdg-desktop-portal|qalculate-gtk|org\\.pulseaudio\\.pavucontrol)$";
                float = true;
              }
              {
                name = "dialogs-float";
                match.title = "^(Open File|Select|Choose a wallpaper|Open Folder|Save As|Library|Choose Where to Download|File Operation Progress|Rename|Copy Files|Move Files|Search Files)$";
                float = true;
              }
              {
                name = "steam-toasts";
                match = {
                  class = "^steam$";
                  title = "^notificationtoasts_.+_desktop$";
                };
                float = true;
                pin = true;
                no_focus = true;
              }
              {
                name = "noctalia-settings";
                match.class = "^dev\\.noctalia\\.Noctalia$";
                float = true;
                size = "1020 900";
              }
            ];
          };

        submaps.screenshot.settings.bind = [
          {
            _args = [
              "r"
              (lib.generators.mkLuaInline "function() hl.exec_cmd(\"noctalia msg screenshot-region\") hl.dispatch(hl.dsp.submap(\"reset\")) end")
            ];
          }
          {
            _args = [
              "f"
              (lib.generators.mkLuaInline "function() hl.exec_cmd(\"noctalia msg screenshot-fullscreen\") hl.dispatch(hl.dsp.submap(\"reset\")) end")
            ];
          }
          {
            _args = [
              "w"
              (lib.generators.mkLuaInline "function() hl.exec_cmd(\"noctalia msg screenshot-window\") hl.dispatch(hl.dsp.submap(\"reset\")) end")
            ];
          }
          {
            _args = [
              "escape"
              (lib.generators.mkLuaInline "hl.dsp.submap(\"reset\")")
            ];
          }
        ];
      };

      services.gnome-keyring = {
        enable = true;
        components = [
          "pkcs11"
          "secrets"
          "ssh"
        ];
      };
    }
  );
}
