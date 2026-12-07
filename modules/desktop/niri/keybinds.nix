# Teclas de atalho do Niri (`wayland.windowManager.niri.settings.binds`).
_: {
  flake.modules.homeManager.desktop-niri = {
    wayland.windowManager.niri.settings.binds = {
      "Mod+T".spawn = [ "kitty" ];
      "Mod+E".spawn = [ "dolphin" ];
      "Mod+Ctrl+E".spawn = [ "luciole" ];

      "Mod+D".spawn-sh = "noctalia msg panel-toggle launcher";
      "Mod+S".spawn-sh = "noctalia msg panel-toggle control-center";
      "Mod+Comma".spawn-sh = "noctalia msg settings-toggle";
      "Mod+Tab".spawn-sh = "noctalia msg window-switcher hold";
      "Mod+Shift+Tab".spawn-sh = "noctalia msg window-switcher hold reverse";
      "Mod+V".spawn-sh = "noctalia msg panel-toggle clipboard";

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

      "Print".spawn-sh = "noctalia msg screenshot-region";
      "Shift+Print".spawn-sh = "noctalia msg screenshot-fullscreen";

      "Mod+F9".spawn-sh = "noctalia msg plugin noctalia/screen_recorder:service all toggle";
      "Mod+Ctrl+R".spawn-sh = "noctalia msg plugin noctalia/screen_recorder:service all replay-toggle";
      "Mod+Ctrl+Shift+R".spawn-sh =
        "noctalia msg plugin noctalia/screen_recorder:service all replay-save";

      "Mod+N".spawn-sh = "noctalia msg notification-dnd-toggle";
      "Mod+Shift+T".spawn-sh = "noctalia msg theme-mode-toggle";

      "Mod+Shift+C".spawn-sh = "noctalia msg caffeine-toggle";
      "Mod+Shift+N".spawn-sh = "noctalia msg nightlight-toggle";
      "Mod+P".spawn-sh = "noctalia msg power-cycle";
      "Mod+Shift+L".spawn-sh = "noctalia msg session lock";

      "Mod+Q".close-window = [ ];
      "Mod+F".maximize-column = [ ];
      "Mod+M".toggle-window-floating = [ ];
      "Mod+Shift+Space".switch-focus-between-floating-and-tiling = [ ];
      "Mod+C".center-column = [ ];
      "Mod+W".toggle-column-tabbed-display = [ ];
      "Mod+Shift+W".set-column-display = "normal";

      "Mod+Minus".set-column-width = "50%";
      "Mod+Equal".set-column-width = "100%";
      "Mod+BracketRight".set-column-width = "75%";
      "Mod+BracketLeft".set-column-width = "25%";
      "Mod+Shift+R".switch-preset-column-width = [ ];

      "Mod+Shift+Q".quit = [ ];
      "Mod+Shift+E".spawn-sh = "niri msg action load-config-file";

      "Mod+Left".focus-column-left = [ ];
      "Mod+Right".focus-column-right = [ ];
      "Mod+Up".focus-window-up = [ ];
      "Mod+Down".focus-window-down = [ ];
      "Mod+Home".focus-column-first = [ ];
      "Mod+End".focus-column-last = [ ];

      "Mod+Shift+Left".move-column-left = [ ];
      "Mod+Shift+Right".move-column-right = [ ];
      "Mod+Shift+Up".move-window-up = [ ];
      "Mod+Shift+Down".move-window-down = [ ];

      "Mod+1".focus-workspace = 1;
      "Mod+2".focus-workspace = 2;
      "Mod+3".focus-workspace = 3;
      "Mod+4".focus-workspace = 4;
      "Mod+5".focus-workspace = 5;
      "Mod+6".focus-workspace = 6;
      "Mod+7".focus-workspace = 7;
      "Mod+8".focus-workspace = 8;
      "Mod+9".focus-workspace = 9;
      "Mod+Shift+1".move-column-to-workspace = 1;
      "Mod+Shift+2".move-column-to-workspace = 2;
      "Mod+Shift+3".move-column-to-workspace = 3;
      "Mod+Shift+4".move-column-to-workspace = 4;
      "Mod+Shift+5".move-column-to-workspace = 5;
      "Mod+Shift+6".move-column-to-workspace = 6;
      "Mod+Shift+7".move-column-to-workspace = 7;
      "Mod+Shift+8".move-column-to-workspace = 8;
      "Mod+Shift+9".move-column-to-workspace = 9;
      "Mod+Page_Down".focus-workspace-down = [ ];
      "Mod+Page_Up".focus-workspace-up = [ ];
      "Mod+Ctrl+Down".move-column-to-workspace-down = [ ];
      "Mod+Ctrl+Up".move-column-to-workspace-up = [ ];

      "Mod+Shift+Slash".show-hotkey-overlay = [ ];
      "Mod+R".toggle-overview = [ ];
      "Mod+Shift+S".spawn-sh = "noctalia msg screenshot-annotate";
    };
  };
}
