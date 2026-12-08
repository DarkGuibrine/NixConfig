# Teclas de atalho e submap de captura do Hyprland.
_: {
  flake.modules.homeManager.desktop-hyprland =
    { lib, ... }:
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
      wayland.windowManager.hyprland = {
        settings.bind = [
          (bind "ALT + T" (exec "kitty"))
          (bind "ALT + Return" (exec "kitty"))
          (bind "ALT + E" (exec "dolphin"))
          (bind "ALT + CTRL + E" (exec "luciole"))

          (bind "ALT + D" (exec "noctalia msg panel-toggle launcher"))
          (bind "ALT + S" (exec "noctalia msg panel-toggle control-center"))
          (bind "ALT + comma" (exec "noctalia msg settings-toggle"))
          (bind "ALT + Tab" (exec "noctalia msg window-switcher hold"))
          (bind "ALT + SHIFT + Tab" (exec "noctalia msg window-switcher hold reverse"))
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
          (bind "ALT + equal" (dsp "hl.dsp.layout(\"colresize 1.0\")"))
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
              "a"
              (lib.generators.mkLuaInline "function() hl.exec_cmd(\"noctalia msg screenshot-annotate\") hl.dispatch(hl.dsp.submap(\"reset\")) end")
            ];
          }
          {
            _args = [
              "d"
              (lib.generators.mkLuaInline "function() hl.exec_cmd(\"noctalia msg annotate\") hl.dispatch(hl.dsp.submap(\"reset\")) end")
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
    };
}
