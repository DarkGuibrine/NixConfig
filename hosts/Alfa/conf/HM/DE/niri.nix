{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  stylix.targets.niri.enable = true;
  stylix.targets.noctalia.enable = true;

  programs.noctalia.enable = true;

  programs.niri.settings = {
    prefer-no-csd = true;
    layout = {
      gaps = 2;
      border = {
        width = 1;
      };
      focus-ring = {
        enable = true;
        width = 1;
      };
      default-column-width = {
        proportion = 0.5;
      };
      always-center-single-column = true;
    };
    binds = {
      # apps que eu uso
      "Alt+T".action.spawn = [ "kitty" ];
      "Alt+E".action.spawn = [ "thunar" ];

      # Noctalia IPC
      "Alt+D".action.spawn-sh = "noctalia msg panel-toggle launcher";
      "Alt+S".action.spawn-sh = "noctalia msg panel-toggle control-center";
      "Alt+Comma".action.spawn-sh = "noctalia msg settings-toggle";
      "Alt+Tab".action.spawn-sh = "noctalia msg window-switcher";

      # Áudio & Brilho
      "XF86AudioRaiseVolume".action.spawn-sh = "noctalia msg volume-up";
      "XF86AudioLowerVolume".action.spawn-sh = "noctalia msg volume-down";
      "XF86AudioMute".action.spawn-sh = "noctalia msg volume-mute";
      "XF86AudioMicMute".action.spawn-sh = "noctalia msg mic-mute";
      "XF86MonBrightnessUp".action.spawn-sh = "noctalia msg brightness-up";
      "XF86MonBrightnessDown".action.spawn-sh = "noctalia msg brightness-down";

      # Mídia
      "XF86AudioPlay".action.spawn-sh = "noctalia msg media toggle";
      "XF86AudioNext".action.spawn-sh = "noctalia msg media next";
      "XF86AudioPrev".action.spawn-sh = "noctalia msg media previous";

      # Screenshots
      "Print".action.spawn-sh = "noctalia msg screenshot-region";
      "Shift+Print".action.spawn-sh = "noctalia msg screenshot-fullscreen";

      # Gravação de tela (plugin screen_recorder)
      "Alt+F9".action.spawn-sh = "noctalia msg plugin noctalia/screen_recorder:service all toggle";
      "Alt+Ctrl+R".action.spawn-sh =
        "noctalia msg plugin noctalia/screen_recorder:service all replay-toggle";
      "Alt+Ctrl+Shift+R".action.spawn-sh =
        "noctalia msg plugin noctalia/screen_recorder:service all replay-save";

      # Notificações & tema
      "Alt+N".action.spawn-sh = "noctalia msg notification-dnd-toggle";
      "Alt+Shift+T".action.spawn-sh = "noctalia msg theme-mode-toggle";

      # Caffeine, night light e power profile
      "Alt+Shift+C".action.spawn-sh = "noctalia msg caffeine-toggle";
      "Alt+Shift+N".action.spawn-sh = "noctalia msg nightlight-toggle";
      "Alt+P".action.spawn-sh = "noctalia msg power-cycle";

      # Janelas
      "Alt+Q".action.close-window = { };
      "Alt+F".action.maximize-column = { };
      "Alt+V".action.toggle-window-floating = { };
      "Alt+Shift+Space".action.switch-focus-between-floating-and-tiling = { };
      "Alt+C".action.center-column = { };
      "Alt+W".action.toggle-column-tabbed-display = { };
      "Alt+Shift+W".action.set-column-display = "normal";

      # Redimensionar coluna (metade / cheia / proporções)
      "Alt+Minus".action.set-column-width = "50%";
      "Alt+Plus".action.set-column-width = "100%";
      "Alt+BracketRight".action.set-column-width = "75%";
      "Alt+BracketLeft".action.set-column-width = "25%";
      "Alt+Shift+R".action.switch-preset-column-width = { };

      # Niri
      "Alt+Shift+Q".action.quit = { };
      "Alt+Shift+E".action.spawn-sh = "niri msg action load-config-file";

      # Foco
      "Alt+Left".action.focus-column-left = { };
      "Alt+Right".action.focus-column-right = { };
      "Alt+Up".action.focus-window-up = { };
      "Alt+Down".action.focus-window-down = { };
      "Alt+H".action.focus-column-left = { };
      "Alt+L".action.focus-column-right = { };
      "Alt+K".action.focus-window-up = { };
      "Alt+J".action.focus-window-down = { };
      "Alt+Home".action.focus-column-first = { };
      "Alt+End".action.focus-column-last = { };

      # Mover
      "Alt+Shift+Left".action.move-column-left = { };
      "Alt+Shift+Right".action.move-column-right = { };
      "Alt+Shift+Up".action.move-window-up = { };
      "Alt+Shift+Down".action.move-window-down = { };
      "Alt+Shift+H".action.move-column-left = { };
      "Alt+Shift+L".action.move-column-right = { };
      "Alt+Shift+K".action.move-window-up = { };
      "Alt+Shift+J".action.move-window-down = { };

      # Workspaces
      "Alt+1".action.focus-workspace = 1;
      "Alt+2".action.focus-workspace = 2;
      "Alt+3".action.focus-workspace = 3;
      "Alt+4".action.focus-workspace = 4;
      "Alt+5".action.focus-workspace = 5;
      "Alt+6".action.focus-workspace = 6;
      "Alt+7".action.focus-workspace = 7;
      "Alt+8".action.focus-workspace = 8;
      "Alt+9".action.focus-workspace = 9;
      "Alt+Shift+1".action.move-column-to-workspace = 1;
      "Alt+Shift+2".action.move-column-to-workspace = 2;
      "Alt+Shift+3".action.move-column-to-workspace = 3;
      "Alt+Shift+4".action.move-column-to-workspace = 4;
      "Alt+Shift+5".action.move-column-to-workspace = 5;
      "Alt+Shift+6".action.move-column-to-workspace = 6;
      "Alt+Shift+7".action.move-column-to-workspace = 7;
      "Alt+Shift+8".action.move-column-to-workspace = 8;
      "Alt+Shift+9".action.move-column-to-workspace = 9;
      "Alt+U".action.focus-workspace-down = { };
      "Alt+I".action.focus-workspace-up = { };
      "Alt+Page_Down".action.focus-workspace-down = { };
      "Alt+Page_Up".action.focus-workspace-up = { };
      "Alt+Ctrl+U".action.move-column-to-workspace-down = { };
      "Alt+Ctrl+I".action.move-column-to-workspace-up = { };

      # Ajuda / overview
      "Alt+Shift+Slash".action.show-hotkey-overlay = { };
      "Alt+R".action.toggle-overview = { };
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
        opacity = 0.92;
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
        opacity = 0.9;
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

}
