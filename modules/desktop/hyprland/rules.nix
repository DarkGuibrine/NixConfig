# Regras de janela (`window_rule`) e de layer (`layer_rule`) do Hyprland.
_: {
  flake.modules.homeManager.desktop-hyprland = {
    wayland.windowManager.hyprland.settings = {
      layer_rule = [
        {
          name = "noctalia";
          match.namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher|desktop-widget-.*)$";
          no_anim = true;
          ignore_alpha = 0.5;
          blur = true;
          blur_popups = true;
          xray = false;
        }
      ];

      window_rule = [
        {
          name = "games-ws";
          match.class = "^(steam.*|com\\.heroicgameslauncher\\.hgl|lutris|com\\.usebottles\\.bottles|retroarch)$";
          workspace = "2 silent";
        }
        {
          name = "games-fs";
          match.class = "^(steam_proton|steam_app.*|com\\.heroicgameslauncher\\.hgl|lutris|com\\.usebottles\\.bottles|retroarch)$";
          fullscreen = true;
        }
        {
          name = "games-tearing";
          match.class = "^(steam_app_[0-9]+|gamescope)$";
          immediate = true;
        }
        {
          name = "utils-float";
          match.class = "^(Emulator|zenity|xdg-desktop-portal|org\\.pulseaudio\\.pavucontrol)$";
          float = true;
        }
        {
          name = "dialogs-float";
          match.title = "^(Open File|Select|Choose a wallpaper|Open Folder|Save As|Library|Choose Where to Download|File Operation Progress|Rename|Copy Files|Move Files|Search Files)$";
          float = true;
        }
        {
          name = "steam-toasts";
          match = {
            class = "^steam$";
            title = "^notificationtoasts_.+_desktop$";
          };
          float = true;
          pin = true;
          no_focus = true;
        }
        {
          name = "noctalia-settings";
          match.class = "^dev\\.noctalia\\.Noctalia$";
          float = true;
          size = "1020 900";
        }
      ];
    };
  };
}
