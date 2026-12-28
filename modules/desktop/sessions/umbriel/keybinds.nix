# Teclas de atalho do Umbriel (programs.umbriel.settings.keybinds).
_: {
  flake.modules.homeManager.desktop-umbriel = _: {
    programs.umbriel.settings.keybinds = {
      "Mod+T" = {
        action = "spawn kitty";
        repeat = false;
      };
      "Mod+Return" = {
        action = "spawn kitty";
        repeat = false;
      };
      "Mod+E" = {
        action = "spawn luciole";
        repeat = false;
      };
      "Mod+Ctrl+E" = {
        action = "spawn luciole";
        repeat = false;
      };

      "Mod+D" = "spawn noctalia msg panel-toggle launcher";
      "Mod+B" = "spawn noctalia msg bar-toggle";
      "Mod+A" = "spawn noctalia msg panel-toggle control-center audio";
      "Mod+S" = "spawn noctalia msg panel-toggle control-center";
      "Mod+Ctrl+S" = "spawn noctalia msg panel-toggle launcher \"/svc\"";
      "Mod+Ctrl+C" = "spawn noctalia msg color-pick";
      "Mod+Comma" = "spawn noctalia msg settings-toggle";
      "Mod+Tab" = "spawn noctalia msg window-switcher hold";
      "Mod+Shift+Tab" = "spawn noctalia msg window-switcher hold reverse";
      "Mod+V" = "spawn noctalia msg panel-toggle clipboard";
      "Mod+F8" = "spawn noctalia msg dock-toggle";
      "Mod+Shift+W" = "spawn noctalia msg panel-toggle wallpaper";
      "Mod+Ctrl+W" = "spawn noctalia msg wallpaper-random";
      "Mod+Shift+I" = "spawn noctalia msg panel-toggle launcher \"/emo\"";
      # Calculadora é provider do launcher, não um painel: o prefixo é `calc`.
      "Mod+Shift+C" = "spawn noctalia msg panel-toggle launcher \"/calc\"";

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
      "submap[screenshot],c" = {
        action = "spawn noctalia msg color-pick";
        submap = "reset";
      };
      "submap[screenshot],Escape" = "submap reset";
      "Print" = "spawn noctalia msg screenshot-region";
      "Shift+Print" = "spawn noctalia msg screenshot-fullscreen";

      "Mod+F9" = "spawn noctalia msg plugin noctalia/screen_recorder:service all toggle";
      "Mod+Ctrl+R" = "spawn noctalia msg plugin noctalia/screen_recorder:service all replay-toggle";
      "Mod+Ctrl+Shift+R" = "spawn noctalia msg plugin noctalia/screen_recorder:service all replay-save";

      "Mod+N" = "spawn noctalia msg notification-dnd-toggle";
      "Mod+Ctrl+N" = "spawn noctalia msg notification-clear-active";
      "Mod+Period" = "spawn noctalia msg notification-invoke-latest";
      "Mod+Shift+T" = "spawn noctalia msg theme-mode-toggle";

      "Mod+Shift+N" = "spawn noctalia msg nightlight-toggle";
      "Mod+Shift+X" = "spawn noctalia msg caffeine-toggle";
      "Mod+P" = "spawn noctalia msg power-cycle";
      "Mod+Shift+O" = "dpms-off";

      "Mod+Q" = {
        action = "window-close";
        repeat = false;
      };
      "Mod+Ctrl+Q" = {
        action = "window-kill";
        repeat = false;
      };
      "Mod+Escape" = "session-quit";
      "Mod+Ctrl+Escape" = "spawn noctalia msg panel-toggle session";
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
      "Mod+Shift+F" = {
        action = "window-toggle-windowed-fullscreen";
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
      "Mod+Shift+Z" = "column-center";
      "Mod+R" = "workspace-set-layout toggle";
      "Mod+Ctrl+1" = "workspace-set-layout scrolling";
      "Mod+Ctrl+2" = "workspace-set-layout dwindle";
      "Mod+Ctrl+3" = "workspace-set-layout master";
      "Mod+Shift+E" = "config-reload";

      "Mod+Minus" = "window-set-primary-extent 0.5";
      "Mod+Equal" = "window-set-primary-extent 1.0";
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
      "Mod+Ctrl+Home" = "column-focus-first";
      "Mod+Ctrl+End" = "column-focus-last";
      "Mod+Grave" = "window-focus-last";
      "Mod+BackSpace" = "window-consume-or-expel-left";
      "Mod+Shift+BackSpace" = "window-consume-or-expel-right";
      "Mod+WheelUp" = "window-focus-left";
      "Mod+WheelDown" = "window-focus-right";
      "Mod+Shift+WheelUp" = "column-move-left";
      "Mod+Shift+WheelDown" = "column-move-right";
      "Mod+Ctrl+WheelUp" = "zoom-in";
      "Mod+Ctrl+WheelDown" = "zoom-out";
      "Mod+MouseMiddle" = {
        action = "overview-toggle";
        repeat = false;
      };
      "Mod+Ctrl+MouseMiddle" = {
        action = "zoom-reset";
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

      "Mod+1" = "workspace-switch --index 1";
      "Mod+2" = "workspace-switch --index 2";
      "Mod+3" = "workspace-switch --index 3";
      "Mod+4" = "workspace-switch --index 4";
      "Mod+5" = "workspace-switch --index 5";
      "Mod+6" = "workspace-switch --index 6";
      "Mod+7" = "workspace-switch --index 7";
      "Mod+8" = "workspace-switch --index 8";
      "Mod+9" = "workspace-switch --index 9";
      "Mod+Shift+1" = "window-move-to-workspace --index 1";
      "Mod+Shift+2" = "window-move-to-workspace --index 2";
      "Mod+Shift+3" = "window-move-to-workspace --index 3";
      "Mod+Shift+4" = "window-move-to-workspace --index 4";
      "Mod+Shift+5" = "window-move-to-workspace --index 5";
      "Mod+Shift+6" = "window-move-to-workspace --index 6";
      "Mod+Shift+7" = "window-move-to-workspace --index 7";
      "Mod+Shift+8" = "window-move-to-workspace --index 8";
      "Mod+Shift+9" = "window-move-to-workspace --index 9";
      "Mod+Page_Down" = "workspace-next";
      "Mod+Page_Up" = "workspace-previous";
      "Mod+0" = "workspace-focus-last";

      "Mod+O" = {
        action = "overview-toggle";
        repeat = false;
      };
      "Mod+I" = {
        action = "overview-toggle spread";
        repeat = false;
      };
      "Mod+Shift+Slash" = "cheatsheet-toggle";
    };
  };
}
