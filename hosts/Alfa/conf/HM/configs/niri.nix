{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  stylix.targets.niri.enable = true;

  programs.niri.settings = {
    spawn-at-startup = [
      { command = [ "noctalia" ]; }
    ];
    binds = {
      # Noctalia IPC
      "Alt+T".action.spawn = [ "kitty" ];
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

      # Notificações & tema
      "Alt+N".action.spawn-sh = "noctalia msg notification-dnd-toggle";
      "Alt+Shift+T".action.spawn-sh = "noctalia msg theme-mode-toggle";

      # Caffeine, night light e power profile
      "Alt+Shift+C".action.spawn-sh = "noctalia msg caffeine-toggle";
      "Alt+Shift+N".action.spawn-sh = "noctalia msg nightlight-toggle";
      "Alt+P".action.spawn-sh = "noctalia msg power-cycle";

      # Janelas
      "Alt+Q".action.close-window = {};
      "Alt+F".action.fullscreen-window = {};
      "Alt+V".action.toggle-window-floating = {};
      "Alt+Shift+Space".action.switch-focus-between-floating-and-tiling = {};
      "Alt+C".action.center-column = {};

      # Foco
      "Alt+Left".action.focus-column-left = {};
      "Alt+Right".action.focus-column-right = {};
      "Alt+Up".action.focus-window-up = {};
      "Alt+Down".action.focus-window-down = {};
      "Alt+H".action.focus-column-left = {};
      "Alt+L".action.focus-column-right = {};
      "Alt+K".action.focus-window-up = {};
      "Alt+J".action.focus-window-down = {};
      "Alt+Home".action.focus-column-first = {};
      "Alt+End".action.focus-column-last = {};

      # Mover
      "Alt+Ctrl+Left".action.move-column-left = {};
      "Alt+Ctrl+Right".action.move-column-right = {};
      "Alt+Ctrl+Up".action.move-window-up = {};
      "Alt+Ctrl+Down".action.move-window-down = {};
      "Alt+Ctrl+H".action.move-column-left = {};
      "Alt+Ctrl+L".action.move-column-right = {};
      "Alt+Ctrl+K".action.move-window-up = {};
      "Alt+Ctrl+J".action.move-window-down = {};

      # Workspaces
      "Alt+U".action.focus-workspace-down = {};
      "Alt+I".action.focus-workspace-up = {};
      "Alt+Page_Down".action.focus-workspace-down = {};
      "Alt+Page_Up".action.focus-workspace-up = {};
      "Alt+Ctrl+U".action.move-column-to-workspace-down = {};
      "Alt+Ctrl+I".action.move-column-to-workspace-up = {};

      # Ajuda / overview
      "Alt+Shift+Slash".action.show-hotkey-overlay = {};
      "Alt+R".action.toggle-overview = {};
    };
    window-rules = [
      {
        geometry-corner-radius = {
          top-left = 20.0;
          top-right = 20.0;
          bottom-right = 20.0;
          bottom-left = 20.0;
        };
        clip-to-geometry = true;
      }
      {
        matches = [ { app-id = "^dev\\.noctalia\\.Noctalia$"; } ];
        open-floating = true;
        default-column-width = { fixed = 1080; };
        default-window-height = { fixed = 920; };
      }
    ];
    layer-rules = [
      {
        matches = [ { namespace = "^noctalia-backdrop"; } ];
        place-within-backdrop = true;
      }
    ];
    debug = {
      "honor-xdg-activation-with-invalid-serial" = [ ];
    };
    outputs = {
      # Ajuste o nome do conector conforme `niri msg outputs`.
      # A refresh rate precisa bater exatamente com a reportada.
      "DP-1" = {
        mode = { width = 1920; height = 1080; refresh = 144.0; };
        scale = 1.0;
        focus-at-startup = true;
      };
    };
  };

}
