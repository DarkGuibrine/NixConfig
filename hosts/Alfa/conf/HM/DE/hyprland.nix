{ config, lib, inputs, pkgs, ... }:
{
  home.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    TERMINAL = "kitty";
  };

  wayland.windowManager.hyprland = {
    enable = true;
    systemd.enable = false;
    # Mesmo pacote do flake usado no system (evita mismatch NixOS x HM)
    package = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;
    portalPackage = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland;
    settings = {
      monitor = [ "DP-1,1920x1080@144,0x0,1,vrr,1" ];
      "$mod" = "ALT";
      "$terminal" = "kitty";
      "$fileManager" = "dolphin";
      env = [
        "NIXOS_OZONE_WL,1"
        "ELECTRON_OZONE_PLATFORM_HINT,auto"
        "PROTON_ENABLE_WAYLAND,1"
      ];

      # ── Master Tutorial: general ──────────────────────────────
      # gaps/borda espelham o Umbriel (gap 3, border 2, radius 5).
      general = {
        gaps_in = 3;
        gaps_out = 3;
        border_size = 2;
        layout = "dwindle";
        allow_tearing = true;
        resize_on_border = true;
        # Cores da borda via Stylix (targets.hyprland) — não definir aqui.
      };

      # ── Tutorial: decoration (blur otimizado igual Umbriel) ───
      decoration = {
        rounding = 5;
        active_opacity = 1.0;
        inactive_opacity = 1.0;
        fullscreen_opacity = 1.0;
        blur = {
          enabled = true;
          size = 5;
          passes = 3;
          new_optimizations = true;
          noise = 0.02;
          brightness = 0.9;
          contrast = 0.9;
          vibrancy = 0.1;
        };
        shadow = {
          enabled = true;
          range = 10;
          offset = "2 2";
          render_power = 3;
        };
      };

      # ── Tutorial: animations (durações iguais às do Umbriel) ──
      animations = {
        enabled = true;
        bezier = [ "easeout, 0.05, 0.9, 0.1, 1.05" ];
        animation = [
          "windowsIn, 1, 2, easeout, popin 90%"
          "windowsOut, 1, 1.5, easeout, fade"
          "windowsMove, 1, 1.5, easeout"
          "workspaces, 1, 2.5, easeout, slide"
          "fadeIn, 1, 2, easeout"
          "fadeOut, 1, 1.5, easeout"
          "layersIn, 1, 2, easeout, fade"
          "layersOut, 1, 1.5, easeout, fade"
        ];
      };

      # ── Tutorial: misc/ecossistema ────────────────────────────
      # Caelestia cuida de wallpaper+lock, então sem hyprpaper/hyprlock.
      misc = {
        disable_hyprland_logo = true;
        disable_splash_rendering = true;
        vfr = true;
        vrr = 1;
        focus_on_activate = false;
        middle_click_paste = false;
      };

      # ── Tutorial: input (igual Umbriel: us altgr-intl, flat) ──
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
          natural_scroll = true;
          tap-to-click = true;
        };
      };

      gestures = {
        workspace_swipe = true;
        workspace_swipe_distance = 200;
      };

      dwindle = {
        pseudotile = true;
        preserve_split = true;
        smart_split = false;
      };

      # ── Regras (porte do window_rule/layer_rule do Umbriel) ───
      # Diálogos utilitários flutuantes
      windowrulev2 = [
        "float, class:^(Emulator|zenity|xdg-desktop-portal|org.pulseaudio.pavucontrol)$"
        "float, title:^(Open File|Select|Choose a wallpaper|Open Folder|Save As|Library|Choose Where to Download|File Operation Progress|Rename|Copy Files|Move Files|Search Files)$"
        # Games: workspace 2 + fullscreen + sem idle (equiv. default_workspace/fullscreen+VRR)
        "workspace 2, class:^(steam.*|com.heroicgameslauncher.hgl|lutris|com.usebottles.bottles|retroarch)$"
        "fullscreen, class:^(steam_proton|steam_app.*|com.heroicgameslauncher.hgl|lutris|com.usebottles.bottles|retroarch)$"
        "immediate, class:^(steam_app_[0-9]+|gamescope)$"
        "idleinhibit fullscreen, class:.*"
        # Toasts do Steam: canto inferior-direito, sem foco (equiv. default_position/pinned)
        "float, title:^notificationtoasts_.+_desktop$"
        "nofocus, title:^notificationtoasts_.+_desktop$"
        "pin, title:^notificationtoasts_.+_desktop$"
      ];

      # Blur nas camadas do Caelestia (equiv. layer_rule do Noctalia)
      layerrule = [
        "blur, match:namespace ^(caelestia-(bar-.+|notification|panel|osd))$"
        "ignore_alpha 0.5, match:namespace ^(caelestia-(bar-.+|notification|panel|osd))$"
      ];
      bind = [
        # Apps (igual Umbriel: Mod+T/Return kitty, Mod+E dolphin)
        "$mod, T, exec, kitty"
        "$mod, Return, exec, kitty"
        "$mod, E, exec, dolphin"

        # Sessão / janelas
        "$mod, Q, killactive,"
        "$mod SHIFT, Q, exec, uwsm stop"
        "$mod, Escape, exec, uwsm stop"
        "$mod SHIFT, L, exec, loginctl lock-session"
        "$mod, F11, fullscreen, 0"
        "$mod, F, fullscreen, 1"
        "$mod, M, togglefloating,"
        "$mod SHIFT, P, pin,"
        "$mod, C, centerwindow,"

        # Foco (setas + Home/Grave)
        "$mod, Left, movefocus, l"
        "$mod, Right, movefocus, r"
        "$mod, Up, movefocus, u"
        "$mod, Down, movefocus, d"
        "$mod, Home, cyclenext,"
        "$mod, Grave, workspace, previous"

        # Foco com mouse (igual Umbriel)
        "$mod, wheelUp, movefocus, l"
        "$mod, wheelDown, movefocus, r"

        # Mover / trocar
        "$mod SHIFT, Left, movewindow, l"
        "$mod SHIFT, Right, movewindow, r"
        "$mod SHIFT, Up, movewindow, u"
        "$mod SHIFT, Down, movewindow, d"
        "$mod CTRL, Right, swapwindow, r"
        "$mod CTRL, Left, swapwindow, l"

        # Workspaces 1-9 (+0 = anterior)
        "$mod, 1, workspace, 1"
        "$mod, 2, workspace, 2"
        "$mod, 3, workspace, 3"
        "$mod, 4, workspace, 4"
        "$mod, 5, workspace, 5"
        "$mod, 6, workspace, 6"
        "$mod, 7, workspace, 7"
        "$mod, 8, workspace, 8"
        "$mod, 9, workspace, 9"
        "$mod, 0, workspace, previous"
        "$mod SHIFT, 1, movetoworkspace, 1"
        "$mod SHIFT, 2, movetoworkspace, 2"
        "$mod SHIFT, 3, movetoworkspace, 3"
        "$mod SHIFT, 4, movetoworkspace, 4"
        "$mod SHIFT, 5, movetoworkspace, 5"
        "$mod SHIFT, 6, movetoworkspace, 6"
        "$mod SHIFT, 7, movetoworkspace, 7"
        "$mod SHIFT, 8, movetoworkspace, 8"
        "$mod SHIFT, 9, movetoworkspace, 9"
        "$mod, Page_Down, workspace, e+1"
        "$mod, Page_Up, workspace, e-1"

        # Screenshots (grim+slurp, sem depender de shell)
        ", Print, exec, grim -g \"$(slurp)\" - | wl-copy"
        "SHIFT, Print, exec, grim - | wl-copy"

        # Caffeine / DPMS (equiv. Mod+Shift+C / Mod+Shift+O do Umbriel)
        "$mod SHIFT, O, exec, hyprctl dispatch dpms off"
      ];
      bindm = [ "$mod, mouse:272, movewindow" "$mod, mouse:273, resizewindow" ];
      # Teclas multimídia (repeat/volume genérico, funciona sem shell)
      bindel = [
        ", XF86AudioRaiseVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%+"
        ", XF86AudioLowerVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%-"
      ];
      bindl = [
        ", XF86AudioMute, exec, wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
        ", XF86AudioMicMute, exec, wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"
        ", XF86AudioPlay, exec, playerctl play-pause"
        ", XF86AudioNext, exec, playerctl next"
        ", XF86AudioPrev, exec, playerctl previous"
        ", XF86AudioStop, exec, playerctl stop"
        ", XF86MonBrightnessUp, exec, brightnessctl s 10%+"
        ", XF86MonBrightnessDown, exec, brightnessctl s 10%-"
      ];
    };
  };
}
