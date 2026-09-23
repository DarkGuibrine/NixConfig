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
  ];

  home.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    TERMINAL = "kitty";
    HYPRCURSOR_SIZE = "24";
    PROTON_ENABLE_WAYLAND = "1";
    DXVK_HDR = "1";
    ELECTRON_OZONE_PLATFORM_HINT = "auto";
    SDL_VIDEODRIVER = "wayland";
  };

  # Expõe sessionVariables do HM ao UWSM (wiki Hyprland on Home Manager -> NixOS UWSM).
  xdg.configFile."uwsm/env".source = "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh";

  wayland.windowManager.hyprland = {
    enable = true;
    package = pkgs.hyprland;
    configType = "lua";
    # Com UWSM (programs.hyprland.withUWSM=true + greetd 'uwsm start hyprland'),
    # o UWSM sobe graphical-session.target — o systemd.enable do HM CONFLITA
    # com o UWSM e deve ficar false (wiki Hyprland/NixOS + UWSM).
    systemd.enable = false;
    xwayland.enable = true;
    settings =
      let
        dsp = expr: lib.generators.mkLuaInline expr;
        exec = cmd: dsp "hl.dsp.exec_cmd(${lib.generators.toLua { } cmd})";
        bind = keys: fn: { _args = [ keys fn ]; };
        bindOpts = keys: fn: opts: { _args = [ keys fn opts ]; };
        locked = { locked = true; };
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
            # mkForce: o target Stylix do HM define default; Stylix é a fonte.
            "col.inactive_border" = lib.mkForce "rgb(${config.lib.stylix.colors.base02})";
            "col.active_border" = lib.mkForce "rgb(${config.lib.stylix.colors.base0D})";
            allow_tearing = true;
          };
          # Scrolling estilo Niri: fita ancora à esquerda, foco só TRAZ a
          # coluna p/ vista (fit) em vez de centralizar sempre. Grade igual
          # à do Umbriel (0.333/0.5/0.667 + cheia).
          scrolling = {
            column_width = 0.5;
            explicit_column_widths = "0.333, 0.5, 0.667, 1.0";
            focus_fit_method = 1; # 1 = fit (Niri), 0 = center
            follow_focus = true;
            follow_min_visible = 0.4;
            fullscreen_on_one_column = true;
            wrap_focus = false; # Umbriel: back_and_forth = false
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
          # Mesmo modo do Umbriel/Niri (`umbriel outputs` / `niri msg outputs`).
          {
            output = "DP-1";
            mode = "1920x1080@143.98";
            position = "auto";
            scale = "1";
            vrr = 2; # 0=off, 1=on, 2=só fullscreen
          }
        ];

        # Autostart (equivale ao exec-once).
        on = [
          {
            _args = [
              "hyprland.start"
              (dsp "function() hl.exec_cmd(\"noctalia\") end")
            ];
          }
        ];

        bind =
          [
            # Apps
            (bind "ALT + T" (exec "kitty"))
            (bind "ALT + Return" (exec "kitty"))
            (bind "ALT + E" (exec "dolphin"))

            # Noctalia IPC
            (bind "ALT + D" (exec "noctalia msg panel-toggle launcher"))
            (bind "ALT + S" (exec "noctalia msg panel-toggle control-center"))
            (bind "ALT + comma" (exec "noctalia msg settings-toggle"))
            (bind "ALT + Tab" (exec "noctalia msg window-switcher"))
            (bind "ALT + V" (exec "noctalia msg panel-toggle clipboard"))

            # Áudio (com repeat no volume) e mídia — valem com tela bloqueada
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

            # Gravação de tela (plugin screen_recorder)
            (bind "ALT + F9" (exec "noctalia msg plugin noctalia/screen_recorder:service all toggle"))
            (bind "ALT + CTRL + R" (exec "noctalia msg plugin noctalia/screen_recorder:service all replay-toggle"))
            (bind "ALT + CTRL + SHIFT + R" (exec "noctalia msg plugin noctalia/screen_recorder:service all replay-save"))

            # Notificações & tema
            (bind "ALT + N" (exec "noctalia msg notification-dnd-toggle"))
            (bind "ALT + SHIFT + T" (exec "noctalia msg theme-mode-toggle"))

            # Caffeine, night light e power profile
            (bind "ALT + SHIFT + C" (exec "noctalia msg caffeine-toggle"))
            (bind "ALT + SHIFT + N" (exec "noctalia msg nightlight-toggle"))
            (bind "ALT + P" (exec "noctalia msg power-cycle"))
            (bind "ALT + SHIFT + O" (dsp "hl.dsp.dpms({ action = \"off\" })"))

            # Janelas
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

            # Foco (fita: l/r entre colunas, u/d dentro da coluna)
            (bind "ALT + left" (dsp "hl.dsp.layout(\"focus l\")"))
            (bind "ALT + right" (dsp "hl.dsp.layout(\"focus r\")"))
            (bind "ALT + up" (dsp "hl.dsp.layout(\"focus u\")"))
            (bind "ALT + down" (dsp "hl.dsp.layout(\"focus d\")"))
            (bind "ALT + Home" (dsp "hl.dsp.layout(\"focus l\")"))
            (bind "ALT + mouse_up" (dsp "hl.dsp.layout(\"focus l\")"))
            (bind "ALT + mouse_down" (dsp "hl.dsp.layout(\"focus r\")"))

            # Mover (troca coluna / move na fita)
            (bind "ALT + SHIFT + left" (dsp "hl.dsp.layout(\"swapcol l\")"))
            (bind "ALT + SHIFT + right" (dsp "hl.dsp.layout(\"swapcol r\")"))
            (bind "ALT + SHIFT + up" (dsp "hl.dsp.window.move({ direction = \"up\" })"))
            (bind "ALT + SHIFT + down" (dsp "hl.dsp.window.move({ direction = \"down\" })"))
            (bind "ALT + SHIFT + mouse_up" (dsp "hl.dsp.layout(\"swapcol l\")"))
            (bind "ALT + SHIFT + mouse_down" (dsp "hl.dsp.layout(\"swapcol r\")"))
            # Largura de coluna (mesmos presets do Umbriel)
            (bind "ALT + minus" (dsp "hl.dsp.layout(\"colresize 0.5\")"))
            (bind "ALT + plus" (dsp "hl.dsp.layout(\"colresize 1.0\")"))
            (bind "ALT + bracketright" (dsp "hl.dsp.layout(\"colresize 0.75\")"))
            (bind "ALT + bracketleft" (dsp "hl.dsp.layout(\"colresize 0.25\")"))
            (bind "ALT + SHIFT + R" (dsp "hl.dsp.layout(\"colresize +conf\")"))

            # Scratchpad (special workspace)
            (bind "ALT + Space" (dsp "hl.dsp.workspace.toggle_special(\"special\")"))
            (bind "ALT + SHIFT + Space" (dsp "hl.dsp.window.move({ workspace = \"special\" })"))

            # Screenshots: submap (conteúdo em `submaps` abaixo) + diretas
            (bind "ALT + SHIFT + S" (dsp "hl.dsp.submap(\"screenshot\")"))
            (bind "Print" (exec "noctalia msg screenshot-region"))
            (bind "SHIFT + Print" (exec "noctalia msg screenshot-fullscreen"))

            # Overview / ajuda (Noctalia não tem overview; window-switcher cobre)
            (bind "ALT + O" (exec "noctalia msg window-switcher"))

            # Arrastar/redimensionar com o mouse
            (bindOpts "ALT + mouse:272" (dsp "hl.dsp.window.drag()") { drag = true; })
            (bindOpts "ALT + mouse:273" (dsp "hl.dsp.window.resize()") { drag = true; })
          ]
          # Workspaces 1-9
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
          # Games na workspace 2, em fullscreen (como no Umbriel)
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
          # Diálogos utilitários flutuantes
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
          # Toasts do Steam flutuantes, fixos e sem foco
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
          # Settings do Noctalia flutuante
          {
            name = "noctalia-settings";
            match.class = "^dev\\.noctalia\\.Noctalia$";
            float = true;
            size = "1020 900";
          }
        ];
      };

    # Submap de screenshot (Mod+Shift+S, r/f/w) — equivale ao do Umbriel.
    # Um bind por tecla: função executa o comando e reseta o submap.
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

  stylix.targets.noctalia.enable = true;
  stylix.targets.qt.enable = lib.mkForce false;
  stylix.targets.kde.enable = true;
}
# Deltas vs Umbriel (sem equivalente no Hyprland, removidos):
# - Mod+Ctrl+1/2/3 (troca scrolling/dwindle/master) — layout único; `hyprctl` troca se precisar.
# - Mod+Alt+R / Mod+Alt+Shift+R (extent secundário) — scrolling tem 1 largura por coluna.
# - Mod+Ctrl+Space / Mod+Ctrl+Tab (scratchpad extra) — cobertos por Mod+Space / Mod+Shift+Space.
# - Mod+Shift+Slash cheatsheet, hot-corners, overview dedicada — Noctalia cobre via launcher/switcher.
# - Mod+Grave (focus-last) e Mod+BackSpace (consume-or-expel) — `hl.dsp.layout("consume_or_expel ...")` via hyprctl se precisar.
