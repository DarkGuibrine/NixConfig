# `[bar.*]`, `[dock]` e `[widget.*]` do Noctalia.
{ lib, ... }:
{
  home.desktop-noctalia =
    { hostDesktop, ... }:
    let
      isUmbriel = hostDesktop == "umbriel";
    in
    {
      programs.noctalia.settings = {
        bar.default = {
          position = "left";
          thickness = 36;
          margin_ends = 0;
          radius = 0;
          shadow = false;
          contact_shadow = false;
          layer = "top";
          capsule = true;
          capsule_fill = "surface_container";
          hover_highlight = true;
          start = [
            "session"
            "launcher"
            "workspaces"
          ];
          end = [
            "media"
            "notifications"
            "clipboard"
            "bluetooth"
            "volume"
            "w-engine-widget"
          ]
          ++ lib.optional isUmbriel "umbriel"
          ++ [
            "phone_connect"
            "tray"
            "recorder"
          ];
          dead_zone.actions = {
            right = "panel-toggle control-center";
            middle = "exec kitty";
            scroll_up = "volume-up";
            scroll_down = "volume-down";
          };
        };

        dock = {
          enabled = true;
          icon_size = 32;
          shadow = false;
          magnification = true;
          magnification_scale = 1.45;
          active_scale = 1.0;
          inactive_scale = 0.85;
          show_running = true;
          show_dots = true;
          launcher_position = "none";
          pinned = [
            "dev.noctalia.luciole"
            "org.kde.dolphin"
            "dev.zed.Zed"
            "opencode-desktop"
            "org.telegram.desktop"
            "kitty"
            "com.github.th-ch.youtube-music"
            "equibop"
            "zen-beta"
          ];
          reserve_space = false;
          smart_auto_hide = true;
        };

        # `enabled = true` sem widgets declarados: o layout fica no
        # `settings.toml` do editor. Para tornar declarativo, use
        # `[desktop_widgets.widget.<id>]` (schema_version 2).
        desktop_widgets.enabled = true;

        widget = {
          phone_connect.type = "icefish/phone-connect:bar";
          recorder.type = "noctalia/screen_recorder:recorder";
          "w-engine-widget".type = "tadomika_ari/w-engine:w-engine-widget";
          tray.drawer = true;
          notifications.hide_when_no_unread = true;
          # Barra vertical de 36 px: mostra só o glifo e revela o valor no hover.
          volume.peek = true;
        }
        // lib.optionalAttrs isUmbriel {
          umbriel.type = "noctalia/umbriel-companion:bar";
        };
      };
    };
}
