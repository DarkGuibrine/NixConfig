# `[bar.*]`, `[dock]` e `[widget.*]` do Noctalia.
{ lib, ... }:
{
  flake.modules.homeManager.desktop-noctalia =
    { osConfig, ... }:
    let
      isUmbriel = osConfig.host.desktop == "umbriel";
    in
    {
      programs.noctalia.settings = {
        bar.default = {
          position = "left";
          thickness = 36;
          reserve_space = true;
          layer = "top";
          background_opacity = 0.86;
          compositor_blur = true;
          border = "outline_variant";
          border_width = 1.0;
          margin_ends = 0;
          margin_edge = 0;
          radius = 0;
          shadow = false;
          contact_shadow = false;
          capsule = true;
          capsule_fill = "surface_container";
          capsule_opacity = 0.92;
          hover_highlight = true;
          show_tooltip = true;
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
            "opencode-go-usage"
            "recorder"
            "tray"
            "clock"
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
          position = "bottom";
          icon_size = 34;
          background_opacity = 0.86;
          compositor_blur = true;
          border = "outline_variant";
          border_width = 1.0;
          radius = 14;
          shadow = true;
          magnification = true;
          magnification_scale = 1.45;
          active_scale = 1.0;
          inactive_scale = 0.88;
          show_running = true;
          show_dots = true;
          show_instance_count = true;
          launcher_position = "none";
          pinned = [
            "dev.noctalia.luciole"
            "dev.zed.Zed"
            "ai.opencode.desktop"
            "kitty"
            "com.github.th-ch.youtube-music"
            "org.telegram.desktop"
            "com.discord.libdiscord"
            "zen-beta"
          ];
          reserve_space = false;
          smart_auto_hide = true;
        };

        # Layout dos widgets fica no `settings.toml` do editor.
        desktop_widgets.enabled = true;

        widget = {
          phone_connect.type = "icefish/phone-connect:bar";
          recorder.type = "noctalia/screen_recorder:recorder";
          "w-engine-widget".type = "tadomika_ari/w-engine:w-engine-widget";
          opencode-go-usage.type = "zumik3-del/opencode-go-usage:bar";
          systemd-units.type = "srounce/systemd:unit-status";
          tray.drawer = true;
          notifications.hide_when_no_unread = true;
          # Barra de 36 px: só o glifo, valor no hover.
          volume.peek = true;
          clock = {
            type = "clock";
            vertical_format = "{:%H\n%M}";
            tooltip_format = "{:%A, %d/%m/%Y}";
          };
        }
        // lib.optionalAttrs isUmbriel {
          umbriel.type = "noctalia/umbriel-companion:bar";
        };
      };
    };
}
