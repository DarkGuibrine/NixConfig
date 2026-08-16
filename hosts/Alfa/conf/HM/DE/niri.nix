{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  programs.noctalia.enable = true;

  programs.niri.settings = {
    prefer-no-csd = true;
    cursor = {
      theme = "default";
      size = 24;
    };
    hotkey-overlay = {
      skip-at-startup = true;
    };
    clipboard = {
      disable-primary = true;
    };
    layout = {
      gaps = 2;
      background-color = "#${config.lib.stylix.colors.base00}";
      border = {
        enable = false;
        width = 1;
      };
      focus-ring = {
        enable = true;
        width = 1;
        active.color = "#${config.lib.stylix.colors.base0D}";
        inactive.color = "#${config.lib.stylix.colors.base02}";
      };
      preset-column-widths = [
        { proportion = 0.33333; }
        { proportion = 0.5; }
        { proportion = 0.66667; }
        { fixed = 1280; }
      ];
      default-column-width = {
        proportion = 0.5;
      };
      always-center-single-column = true;
      insert-hint.display.color = "#${config.lib.stylix.colors.base0D}80";
      tab-indicator = {
        hide-when-single-tab = true;
        place-within-column = true;
      };
      shadow = {
        softness = 30;
        spread = 5;
        offset.x = 0;
        offset.y = 5;
        color = "#00000070";
      };
    };
    input = {
      mouse = {
        natural-scroll = false;
        accel-speed = 0.2;
        accel-profile = "flat";
        scroll-factor = 1.0;
      };
      mod-key = "Alt";
      mod-key-nested = "Alt";
    };
    binds = {
      # apps que eu uso
      "Mod+T".action.spawn = [ "kitty" ];
      "Mod+E".action.spawn = [ "dolphin" ];

      # Noctalia IPC
      "Mod+D".action.spawn-sh = "noctalia msg panel-toggle launcher";
      "Mod+S".action.spawn-sh = "noctalia msg panel-toggle control-center";
      "Mod+Comma".action.spawn-sh = "noctalia msg settings-toggle";
      "Mod+Tab".action.spawn-sh = "noctalia msg window-switcher";

      # Áudio & Brilho
      "XF86AudioRaiseVolume" = {
        action.spawn-sh = "noctalia msg volume-up";
        allow-when-locked = true;
      };
      "XF86AudioLowerVolume" = {
        action.spawn-sh = "noctalia msg volume-down";
        allow-when-locked = true;
      };
      "XF86AudioMute" = {
        action.spawn-sh = "noctalia msg volume-mute";
        allow-when-locked = true;
      };
      "XF86AudioMicMute" = {
        action.spawn-sh = "noctalia msg mic-mute";
        allow-when-locked = true;
      };
      "XF86MonBrightnessUp" = {
        action.spawn-sh = "noctalia msg brightness-up";
        allow-when-locked = true;
      };
      "XF86MonBrightnessDown" = {
        action.spawn-sh = "noctalia msg brightness-down";
        allow-when-locked = true;
      };

      # Mídia
      "XF86AudioPlay" = {
        action.spawn-sh = "noctalia msg media toggle";
        allow-when-locked = true;
      };
      "XF86AudioNext" = {
        action.spawn-sh = "noctalia msg media next";
        allow-when-locked = true;
      };
      "XF86AudioPrev" = {
        action.spawn-sh = "noctalia msg media previous";
        allow-when-locked = true;
      };
      "XF86AudioStop" = {
        action.spawn-sh = "noctalia msg media stop";
        allow-when-locked = true;
      };

      # Screenshots
      "Print".action.spawn-sh = "noctalia msg screenshot-region";
      "Shift+Print".action.spawn-sh = "noctalia msg screenshot-fullscreen";

      # Gravação de tela (plugin screen_recorder)
      "Mod+F9".action.spawn-sh = "noctalia msg plugin noctalia/screen_recorder:service all toggle";
      "Mod+Ctrl+R".action.spawn-sh =
        "noctalia msg plugin noctalia/screen_recorder:service all replay-toggle";
      "Mod+Ctrl+Shift+R".action.spawn-sh =
        "noctalia msg plugin noctalia/screen_recorder:service all replay-save";

      # Notificações & tema
      "Mod+N".action.spawn-sh = "noctalia msg notification-dnd-toggle";
      "Mod+Shift+T".action.spawn-sh = "noctalia msg theme-mode-toggle";

      # Caffeine, night light e power profile
      "Mod+Shift+C".action.spawn-sh = "noctalia msg caffeine-toggle";
      "Mod+Shift+N".action.spawn-sh = "noctalia msg nightlight-toggle";
      "Mod+P".action.spawn-sh = "noctalia msg power-cycle";

      # Janelas
      "Mod+Q".action.close-window = { };
      "Mod+F".action.maximize-column = { };
      "Mod+V".action.toggle-window-floating = { };
      "Mod+Shift+Space".action.switch-focus-between-floating-and-tiling = { };
      "Mod+C".action.center-column = { };
      "Mod+W".action.toggle-column-tabbed-display = { };
      "Mod+Shift+W".action.set-column-display = "normal";

      # Redimensionar coluna (metade / cheia / proporções)
      "Mod+Minus".action.set-column-width = "50%";
      "Mod+Plus".action.set-column-width = "100%";
      "Mod+BracketRight".action.set-column-width = "75%";
      "Mod+BracketLeft".action.set-column-width = "25%";
      "Mod+Shift+R".action.switch-preset-column-width = { };

      # Niri
      "Mod+Shift+Q".action.quit = { };
      "Mod+Shift+E".action.spawn-sh = "niri msg action load-config-file";

      # Foco
      "Mod+Left".action.focus-column-left = { };
      "Mod+Right".action.focus-column-right = { };
      "Mod+Up".action.focus-window-up = { };
      "Mod+Down".action.focus-window-down = { };
      "Mod+Home".action.focus-column-first = { };
      "Mod+End".action.focus-column-last = { };

      # Mover
      "Mod+Shift+Left".action.move-column-left = { };
      "Mod+Shift+Right".action.move-column-right = { };
      "Mod+Shift+Up".action.move-window-up = { };
      "Mod+Shift+Down".action.move-window-down = { };

      # Workspaces
      "Mod+1".action.focus-workspace = 1;
      "Mod+2".action.focus-workspace = 2;
      "Mod+3".action.focus-workspace = 3;
      "Mod+4".action.focus-workspace = 4;
      "Mod+5".action.focus-workspace = 5;
      "Mod+6".action.focus-workspace = 6;
      "Mod+7".action.focus-workspace = 7;
      "Mod+8".action.focus-workspace = 8;
      "Mod+9".action.focus-workspace = 9;
      "Mod+Shift+1".action.move-column-to-workspace = 1;
      "Mod+Shift+2".action.move-column-to-workspace = 2;
      "Mod+Shift+3".action.move-column-to-workspace = 3;
      "Mod+Shift+4".action.move-column-to-workspace = 4;
      "Mod+Shift+5".action.move-column-to-workspace = 5;
      "Mod+Shift+6".action.move-column-to-workspace = 6;
      "Mod+Shift+7".action.move-column-to-workspace = 7;
      "Mod+Shift+8".action.move-column-to-workspace = 8;
      "Mod+Shift+9".action.move-column-to-workspace = 9;
      "Mod+Page_Down".action.focus-workspace-down = { };
      "Mod+Page_Up".action.focus-workspace-up = { };
      "Mod+Ctrl+Down".action.move-column-to-workspace-down = { };
      "Mod+Ctrl+Up".action.move-column-to-workspace-up = { };

      # Ajuda / overview / screenshot
      "Mod+Shift+Slash".action.show-hotkey-overlay = { };
      "Mod+R".action.toggle-overview = { };
      "Mod+Shift+S".action.spawn-sh = "noctalia msg screenshot";
    };
    animations = {
      "window-open".kind.easing = {
        duration-ms = 200;
        curve = "ease-out-cubic";
      };
      "window-close".kind.easing = {
        duration-ms = 200;
        curve = "ease-out-cubic";
      };
      "window-movement".kind.easing = {
        duration-ms = 150;
        curve = "ease-out-cubic";
      };
      "workspace-switch".kind.easing = {
        duration-ms = 150;
        curve = "ease-out-cubic";
      };
      "horizontal-view-movement".kind.easing = {
        duration-ms = 150;
        curve = "ease-out-cubic";
      };
    };
    spawn-at-startup = [
      { command = [ "noctalia" ]; }
    ];
    window-rules = [
      {
        geometry-corner-radius = {
          top-left = 1.0;
          top-right = 1.0;
          bottom-right = 1.0;
          bottom-left = 1.0;
        };
        clip-to-geometry = true;
      }
      {
        matches = [ { app-id = "^dev\\.noctalia\\.Noctalia$"; } ];
        open-floating = true;
        default-column-width = {
          fixed = 1080;
        };
        default-window-height = {
          fixed = 920;
        };
      }
      {
        matches = [ { app-id = "^(app\\.zen|zen)"; } ];
        default-column-width = {
          proportion = 0.5;
        };
      }
      {
        matches = [ { app-id = "^(org\\.equibop|equibop)"; } ];
        default-column-width = {
          proportion = 0.5;
        };
      }
    ];
    layer-rules = [
      {
        matches = [ { namespace = "^noctalia-backdrop"; } ];
        place-within-backdrop = true;
      }
      {
        matches = [ { namespace = "^noctalia"; } ];
      }
    ];
    debug = {
      "honor-xdg-activation-with-invalid-serial" = [ ];
    };
    outputs = {
      # Ajuste o nome do conector conforme `niri msg outputs`.
      # A refresh rate precisa bater exatamente com a reportada.
      "DP-1" = {
        mode = {
          width = 1920;
          height = 1080;
          refresh = 143.981;
        };
        scale = 1.0;
        focus-at-startup = true;
        variable-refresh-rate = "on-demand";
      };
    };
  };

  imports = [
    inputs.noctalia.homeModules.default
  ];

  stylix.targets.niri.enable = true;
  stylix.targets.noctalia.enable = true;
  stylix.targets.kde.enable = true;

  # O Stylix coloca o color scheme no profile, mas o Dolphin (via XDG_DATA_DIRS
  # da sessão niri) nem sempre o encontra. Grava em ~/.local/share/color-schemes
  # que é o local XDG padrão que apps KDE sempre buscam.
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

  # Garante que o Dolphin use o color scheme TokyoNight do Stylix,
  # lido de ~/.config/kdeglobals (precedência sobre XDG_CONFIG_DIRS).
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
