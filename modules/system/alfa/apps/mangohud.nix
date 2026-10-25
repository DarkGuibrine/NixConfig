{ ... }:
{
  hosts.Alfa.home =
    { pkgs, ... }:
    {
      programs.mangohud = {
        enable = true;
        package = pkgs.mangohud_git;
        settings = {
          legacy_layout = false;

          # --- Comportamento e Posição ---
          no_display = false;
          position = "top-left";
          round_corners = 8;
          hud_compact = false;

          # --- Limites de FPS e VSync (Otimizado para o monitor 144Hz) ---
          fps_limit = [
            0
            144
            120
            60
          ];
          fps_limit_method = "late";
          show_fps_limit = true;

          # --- Métricas de FPS e Frametime ---
          fps = true;
          fps_color_change = true;
          fps_value = [
            30
            60
          ];
          fps_metrics = [
            "avg"
            "0.01"
            "0.001"
          ];
          frametime = true;
          frame_timing = true;

          # --- Telemetria da GPU (Intel Arc B570) ---
          gpu_list = 0;
          gpu_stats = true;
          gpu_text = "GPU";
          gpu_load_change = true;
          gpu_load_value = [
            60
            90
          ];
          gpu_temp = true;
          gpu_core_clock = true;
          gpu_power = true;
          throttling_status = true;
          vram = true;
          proc_vram = true;

          # --- Telemetria da CPU (Ryzen 5 5500) ---
          cpu_stats = true;
          cpu_text = "CPU";
          cpu_load_change = true;
          cpu_load_value = [
            60
            90
          ];
          cpu_temp = true;
          cpu_mhz = true;
          cpu_power = true;
          ram = true;

          # --- Informações Extras & Sessão ---
          time = true;
          time_format = "%H:%M";
          gamemode = false;
          wine = false;
          device_battery = "gamepad";

          # --- Player de Mídia ---
          media_player = false;
          media_player_format = "{title};{artist};{album}";

          # --- Atalhos de Interação ---
          toggle_hud = "Shift_R+F12";
          toggle_hud_position = "Shift_R+F11";
          toggle_fps_limit = "Shift_L+F1";
          toggle_preset = "Shift_R+F10";
          toggle_logging = "Shift_L+F2";
          output_folder = "/home/gui/.local/share/goverlay";

          # --- Blacklist ---
          blacklist = [
            "zenity"
            "protonplus"
            "lsfg-vk-ui"
            "bazzar"
            "gnome-calculator"
            "pamac-manager"
            "lact"
            "ghb"
            "bitwig-studio"
            "ptyxis"
            "yumex"
            "kwin_wayland"
            "kwin_x11"
            "plasmashell"
            "startplasma-wayland"
            "plasmalogin"
            "kded6"
            "ksmserver"
          ];
        };
      };
    };
}
