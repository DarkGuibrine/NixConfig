# `[shell]`: comportamento global, launcher, sessão, screenshot e painéis.
_: {
  home.desktop-noctalia =
    { config, hostDesktop, ... }:
    let
      isUmbriel = hostDesktop == "umbriel";
      isNiri = hostDesktop == "niri";
    in
    {
      programs.noctalia.settings = {
        shell = {
          avatar_path = "${config.home.homeDirectory}/Downloads/Fotos/Fotos perfil/kashira.png";
          umbriel_overview_type_to_launch_enabled = isUmbriel;
          umbriel_overview_close_on_launch_enabled = isUmbriel;
          umbriel_audio_provider_enabled = isUmbriel;
          niri_overview_type_to_launch_enabled = isNiri;
          niri_overview_close_on_launch_enabled = isNiri;
          telemetry_enabled = false;
          offline_mode = false;
          panel = {
            transparency_mode = "solid";
            floating_layer = "top";
            floating_offset = 8;
            shadow = false;
            borders = true;
            border_color = "outline_variant";
            border_width = 1.0;
            open_near_click_launcher = true;
            open_near_click_clipboard = true;
            open_near_click_control_center = true;
          };
          popup_shadows = true;
          polkit_agent = true;
          setup_wizard_enabled = false;
          greeter_sync.auto_sync = true;
          launch_apps_as_systemd_services = true;
          settings_show_advanced = true;
          # Atalhos estilo readline em todo campo de texto (Ctrl+A vai ao
          # início em vez de selecionar tudo, Ctrl+U apaga até o início).
          readline_shortcuts = true;
          # Screen time desligado: a aba está oculta em `[control_center]`, então
          # não há superfície que consuma o tracking. Reative os dois juntos.
          screen_time_enabled = false;
          window_switcher.mru = true;
          mpris.blacklist = [ "whatsapp" ];
          launcher = {
            categories = true;
            app_grid = false;
            default_view = "all";
            sort_by_usage = false;
            show_app_actions = false;
            width = 600;
            providers = {
              calculator.global = true;
              emoji.prefix = "emo";
              wallpaper.prefix = "wall";
              windows.prefix = "win";
            };
          };
          screenshot = {
            confirm_region = true;
            copy_to_clipboard = true;
          };
          session.actions = [
            {
              action = "lock";
              countdown_seconds = 0.0;
              enabled = true;
              shortcut = "1";
              variant = "default";
            }
            {
              action = "logout";
              countdown_seconds = 0.0;
              enabled = true;
              shortcut = "2";
              variant = "default";
            }
            {
              action = "lock_and_suspend";
              countdown_seconds = 0.0;
              enabled = false;
              shortcut = "3";
              variant = "default";
            }
            {
              action = "reboot";
              countdown_seconds = 0.0;
              enabled = true;
              shortcut = "4";
              variant = "default";
            }
            {
              action = "shutdown";
              countdown_seconds = 0.0;
              enabled = true;
              shortcut = "5";
              variant = "destructive";
            }
          ];
        };
      };
    };
}
