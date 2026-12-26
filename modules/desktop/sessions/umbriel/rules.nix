# Regras de janela (window_rule) e de layer (layer_rule) do Umbriel.
_: {
  flake.modules.homeManager.desktop-umbriel = { config, ... }: {
    programs.umbriel.settings = {
      window_rule = [
        {
          match.app_id = "^scratchpad-terminal$";
          default_scratchpad = "terminal";
        }
        {
          match.app_id = "^scratchpad-music$";
          default_scratchpad = "music";
        }

        {
          blur = true;
          blur_optimized = true;
        }

        {
          match.app_id = "^(steam_app_[0-9]+|gamescope)$";
          tearing = true;
          vrr = "always";
          confine_pointer = true;
        }
        {
          match.content_type = "game";
          vrr = "always";
          default_fullscreen = true;
          confine_pointer = true;
        }
        {
          match.xdg_tag = "^proton-game$";
          default_fullscreen = true;
        }
        {
          match.app_id = "^(com\\.obsproject\\.Studio|discord|vesktop|com\\.discord\\.libdiscord|discord-phoenix)$";
          background_render = true;
        }
        {
          match.app_id = "^(\\.virt-manager-wrapped|virt-manager)$";
          allow_shortcuts_inhibit = false;
        }
        {
          match.app_id = "^(Emulator|zenity|xdg-desktop-portal.*|org\\.pulseaudio\\.pavucontrol)$";
          default_floating = true;
        }
        {
          match.layout = "stacking";
          title_bar = "on";
        }
        {
          match.title = "^(Open File|Select|Choose a wallpaper|Open Folder|Save As|Library|Choose Where to Download|File Operation Progress|Rename|Copy Files|Move Files|Search Files)";
          default_floating = true;
        }
        {
          match.title = "^(Picture-in-Picture|Picture in picture)$";
          default_floating = true;
          default_maximize = false;
          default_focused = false;
          focus_on_activate = false;
          default_position = {
            x = 20;
            y = 20;
            anchor = "bottom_right";
          };
        }
        {
          match.app_id = "^(steam.*|com\\.heroicgameslauncher\\.hgl|lutris|com\\.usebottles\\.bottles|retroarch)$";
          default_workspace = 2;
        }
        {
          match.app_id = "^(steam_proton|steam_app.*|com\\.heroicgameslauncher\\.hgl|lutris|com\\.usebottles\\.bottles|retroarch)$";
          default_fullscreen = true;
        }
        {
          match.title = "^notificationtoasts_.+_desktop";
          default_position = {
            x = 0;
            y = 0;
            anchor = "bottom_right";
          };
          default_focused = false;
          default_pinned = true;
        }
        {
          match.is_cast_target = true;
          border_color_focused = "#${config.lib.stylix.colors.base0B}FF";
          border_color_unfocused = "#${config.lib.stylix.colors.base0B}FF";
        }
        {
          match.app_id = "^dev\\.noctalia\\.Noctalia$";
          default_floating = true;
          default_floating_size_px = {
            width = 1020;
            height = 900;
          };
          blur_popups = false;
        }
        {
          match.app_id = "^dev\\.noctalia\\.UmbrielSharePicker$";
          default_floating = true;
          default_floating_size_px = {
            width = 800;
            height = 600;
          };
          default_position = {
            x = 32;
            y = 32;
            anchor = "bottom_right";
          };
        }
        {
          match.app_id = "^dev\\.lemmy\\.swash$";
          default_floating = true;
          default_floating_size_px = {
            width = 1000;
            height = 900;
          };
        }
      ];

      # Barra e desktop-widgets ficam sobre o papel de parede e mantêm o blur
      # cacheado (`blur_optimized = true` padrão); apenas superfícies flutuantes
      # sobre janelas usam blur em tempo real (`blur_optimized = false`).
      layer_rule = [
        {
          match.namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd|window-switcher|desktop-widget-[^\"]*)$";
          blur = true;
          blur_ignore_alpha = 0.5;
          blur_popups = true;
        }
        {
          match.namespace = "^noctalia-(notification|dock|panel|attached-panel|osd|window-switcher)$";
          blur_optimized = false;
        }
        {
          match.namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd|desktop-widget-[^\"]*)$";
          backdrop_effect = "liquid-glass";
          blur_ignore_alpha = 0.0;
        }
      ];
    };
  };
}
