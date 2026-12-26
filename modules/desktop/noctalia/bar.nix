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
          thickness = 32;
          margin_ends = 0;
          radius = 0;
          background_opacity = 0.85;
          shadow = false;
          contact_shadow = false;
          layer = "top";
          capsule = false;
          hover_highlight = true;
          font_scale = 0.9;
          scale = 0.95;
          padding = 12;
          widget_spacing = 4;
          start = [
            "launcher"
            "workspaces"
            "clock"
          ];
          end = [
            "media"
            "notifications"
            "clipboard"
            "network"
            "bluetooth"
            "brightness"
            "volume"
            "privacy"
            "w-engine-widget"
          ]
          ++ lib.optional isUmbriel "umbriel"
          ++ [
            "phone_connect"
            "autoclicker"
            "tray"
            "recorder"
            "session"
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
            "dev.zed.Zed"
            "ai.opencode.desktop"
            "org.telegram.desktop"
            "kitty"
            "com.github.th-ch.youtube-music"
            "com.discord.libdiscord"
            "zen-beta"
          ];
          reserve_space = false;
          smart_auto_hide = true;
        };

        # Layout dos widgets fica no `settings.toml` do editor.
        desktop_widgets.enabled = true;

        widget = {
          clock = {
            format = "{:%H:%M}";
            vertical_format = "{:%H\n%M}";
            tooltip_format = "{:%A, %B %d, %Y}";
          };
          network = {
            show_label = true;
            peek = true;
            vpn_status = "both";
          };
          brightness = {
            show_glyph = true;
            show_label = true;
            peek = true;
          };
          privacy = {
            type = "privacy";
            hide_inactive = true;
            icon_spacing = 6;
          };
          media = {
            hide_when_no_media = true;
            hide_when_idle = true;
            actions.scroll_up = "volume-up";
          };
          phone_connect.type = "icefish/phone-connect:bar";
          # Só aparece na barra enquanto está clicando (clique = parar).
          autoclicker.type = "amirfarzamnia/autoclicker:widget";
          recorder.type = "noctalia/screen_recorder:recorder";
          "w-engine-widget".type = "tadomika_ari/w-engine:w-engine-widget";
          tray.drawer = true;
          notifications.actions.right = "notification-dnd-toggle";
          notifications.hide_when_no_unread = true;
          # Barra de 32 px: só o glifo, valor no hover.
          volume.peek = true;
          volume.actions.middle = "volume-mute";
        }
        // lib.optionalAttrs isUmbriel {
          umbriel.type = "noctalia/umbriel-companion:bar";
        };
      };
    };
}
