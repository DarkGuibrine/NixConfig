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
            "autoclicker"
            "tray"
            "recorder"
            "opencode-go-usage"
            "systemd-units"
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
          # Só aparece na barra enquanto está clicando (clique = parar).
          autoclicker.type = "amirfarzamnia/autoclicker:widget";
          recorder.type = "noctalia/screen_recorder:recorder";
          "w-engine-widget".type = "tadomika_ari/w-engine:w-engine-widget";
          opencode-go-usage.type = "zumik3-del/opencode-go-usage:bar";
          systemd-units.type = "srounce/systemd:unit-status";
          tray.drawer = true;
          notifications.hide_when_no_unread = true;
          # Barra de 36 px: só o glifo, valor no hover.
          volume.peek = true;
        }
        // lib.optionalAttrs isUmbriel {
          umbriel.type = "noctalia/umbriel-companion:bar";
        };
      };
    };
}
