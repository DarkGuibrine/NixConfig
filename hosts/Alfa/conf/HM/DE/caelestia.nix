{ config, lib, inputs, pkgs, ... }:
{
  imports = [
    ./hyprland.nix
    inputs.caelestia-shell.homeManagerModules.default
  ];

  # Binds do Caelestia (IPC via `caelestia shell -s` para listar todos).
  # Doc shell: launcher `>wallpaper`, `>scheme`; global shortcuts via Hyprland.
  wayland.windowManager.hyprland.settings.bind = [
    "$mod, D, exec, caelestia shell launcher toggle"
    "$mod, S, exec, caelestia shell nexus open"
    "$mod, N, exec, caelestia shell notifCenter toggle"
    "$mod, L, exec, loginctl lock-session"
  ];

  programs.caelestia = {
    enable = true;
    # Doc nix (hm-module): service systemd com restart automático ao mudar
    # shell.json. Sob UWSM o WantedBy=graphical-session.target é ativado
    # pelo `uwsm start`, então NÃO usar exec-once aqui (evita 2 instâncias).
    systemd = {
      enable = true;
      target = "graphical-session.target";
    };
    settings = {
      general.apps = {
        terminal = [ "kitty" ];
        audio = [ "pwvucontrol" ];
        explorer = [ "dolphin" ];
      };
      bar = {
        persistent = true;
        clock = {
          showDate = true;
          showIcon = true;
        };
      };
      background.desktopClock.enable = false;
      notifs = {
        expire = true;
        defaultExpireTimeout = 5000;
      };
      osd = {
        enabled = true;
        hideDelay = 2000;
        enableBrightness = true;
      };
      paths = {
        wallpaperDir = "~/Pictures/Wallpapers";
        lyricsDir = "~/Music/lyrics/";
      };
      services = {
        defaultPlayer = "Spotify";
        weatherLocation = "Riachao Do Jacuipe, Brasil";
        weatherUnits = "metric";
        audioIncrement = 0.05;
        brightnessIncrement = 0.05;
      };
      session.commands.logout = [ "uwsm" "stop" ];
    };
    cli = {
      enable = true;
      settings = {
        theme.enableGtk = false;
      };
    };
  };

  # Doc shell (PFP/Wallpapers): launcher lê ~/Pictures/Wallpapers e ~/.face.
  # Garante os diretórios existirem de forma declarativa.
  xdg.userDirs.pictures = lib.mkDefault "${config.home.homeDirectory}/Pictures";
  home.activation.caelestiaDirs = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p "$HOME/Pictures/Wallpapers" "$HOME/Music/lyrics"
  '';
}
