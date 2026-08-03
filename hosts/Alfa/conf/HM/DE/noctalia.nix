{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{
  ## Noctalia 100% declarativo via home-manager.
  ## Fonte: overrides da GUI salvos em ~/.local/state/noctalia/settings.toml.
  ## Nota: o target do stylix injeta [theme] (source=custom, custom_palette=stylix),
  ## [theme.templates] acima é independente do source do palette.
  programs.noctalia.settings = {
    # ── Bar ──────────────────────────────────────────────────────────────────
    bar.default = {
      position = "left";
      thickness = 36;
      margin_ends = 0;
      radius = 0;
      font_family = "DejaVu Sans";
      start = [ "session" "launcher" "workspaces" ];
      end = [ "media" "notifications" "clipboard" "bluetooth" "volume" "w-engine-widget" "bar" "tray" "recorder" ];
    };

    # ── Brightness ──────────────────────────────────────────────────────────
    brightness = {
      enable_ddcutil = true;
      sync_all_monitors = true;
    };

    # ── Calendar ──────────────────────────────────────────────────────────
    calendar = {
      enabled = true;
      account.personal_google = {
        type = "google";
      };
    };

    # ── Dock ─────────────────────────────────────────────────────────────
    dock = {
      enabled = true;
      icon_size = 32;
      pinned = [
        "thunar"
        "dev.zed.Zed"
        "org.telegram.desktop"
        "kitty"
        "com.github.th-ch.youtube-music"
        "equibop"
        "zen-beta"
      ];
      reserve_space = false;
      smart_auto_hide = true;
    };

    # ── Location ──────────────────────────────────────────────────────────
    location = {
      address = "Riachao Do Jacuipe, Brasil";
      latitude = -11.81;
      longitude = -39.39;
    };

    # ── Lockscreen widgets (desabilitado, mas preservado da GUI) ──────────
    lockscreen_widgets = {
      enabled = false;
      widget_order = [ "lockscreen-login-box@DP-1" ];
      grid = {
        cell_size = 16;
        major_interval = 4;
        visible = true;
      };
      widget."lockscreen-login-box@DP-1" = {
        type = "login_box";
        output = "DP-1";
        box_width = 810.0;
        box_height = 196.0;
        cx = 960.0;
        cy = 898.0;
        rotation = 0.0;
        settings = {
          background_color = "surface_variant";
          background_opacity = 0.88;
          background_radius = 12.0;
          center_password_text = false;
          input_opacity = 1.0;
          input_radius = 6.0;
          layout = "regular";
          show_caps_lock = true;
          show_keyboard_layout = true;
          show_login_button = true;
          show_media = true;
          show_session_buttons = true;
          show_unlock_hint = true;
          show_weather = true;
        };
      };
    };

    # ── Plugins ────────────────────────────────────────────────────────────
    plugins.enabled = [
      "icefish/phone-connect"
      "noctalia/screen_recorder"
      "tadomika_ari/w-engine"
    ];

    plugin_settings."noctalia/screen_recorder" = {
      audio_codec = "aac";
      audio_source = "both";
      color_range = "full";
      directory = "/home/gui/Vídeos";
      hide_inactive = true;
      video_source = "focused";
    };

    # ── Blur / transparência (glass) ──────────────────────────────────────
    backdrop = {
      blur_intensity = 0.5;
      tint_intensity = 0.1;
    };

    # ── Shell / Launcher / Screenshot ────────────────────────────────────
    shell = {
      panel.transparency_mode = "glass";
      polkit_agent = true;
      launcher = {
        app_grid = true;
        sort_by_usage = false;
      };
      screenshot = {
        confirm_region = true;
      };
    };

    # ── Tema (palette vem do stylix; templates independem do source) ──────
    theme = {
      # builtin / community_palette ficam inativos enquanto source=custom (stylix):
      builtin = "Catppuccin";
      community_palette = "Zenbones";
      templates = {
        builtin_ids = [ "btop" ];
        community_ids = [
          "opencode"
          "pear-desktop"
          "zen-browser"
          "discord"
          "telegram"
          "zed"
          "heroiclauncher"
          "prismlauncher"
          "steam"
          "obs"
          "papirus-icons"
        ];
      };
    };

    # ── Wallpaper ─────────────────────────────────────────────────────────
    wallpaper = {
      directory = "/home/gui/Downloads/Fotos/Wallpaper";
      fill_color = "on_primary";
      fill_mode = "fit";
      default.path = "/home/gui/Downloads/Fotos/Wallpaper/1004646.jpg";
      monitors."DP-1".path = "/home/gui/.local/share/Steam/steamapps/workshop/content/431960/3639948534/preview.gif";
    };

    # ── Widgets de plugin (adicionados à barra) ───────────────────────────
    widget = {
      "w-engine-widget".type = "tadomika_ari/w-engine:w-engine-widget";
      bar.type = "icefish/phone-connect:bar";
      recorder.type = "noctalia/screen_recorder:recorder";
      tray.drawer = true;
    };
  };
}