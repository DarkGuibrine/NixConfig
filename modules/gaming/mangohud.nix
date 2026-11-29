# MangoHud: layout ordenado e cores do Stylix. Arquivo separado porque o
# `legacy_layout=0` exige controlar a ordem linha a linha do MangoHud.conf.
_: {
  home.gaming =
    {
      config,
      hostMonitor,
      lib,
      ...
    }:
    let
      c = config.lib.stylix.colors;
      fpsLimits = lib.concatStringsSep "," (
        lib.unique [
          "0"
          (toString hostMonitor.refresh)
          "120"
          "60"
        ]
      );
    in
    {
      # Com legacy_layout=0, o MangoHud renderiza as métricas rigorosamente na ordem
      # em que aparecem no arquivo. Usamos xdg.configFile com lib.mkForce para evitar
      # que o Home Manager ordene os atributos alfabeticamente.
      xdg.configFile."MangoHud/MangoHud.conf".text = lib.mkForce ''
        # Configuração do MangoHud (Layout ordenado personalizado)
        legacy_layout=0
        no_display=1

        # --- Aparência, Tamanho e Fundo Transparente ---
        background_alpha=0.0
        alpha=1.0
        font_size=22
        font_size_text=22
        font_scale=1.0
        text_outline=1
        text_outline_color=${c.base00}
        position=top-left
        round_corners=8

        # --- LINHA 1: CPU (Uso %, Temperatura, RAM) ---
        cpu_stats
        cpu_load_change
        cpu_temp
        ram

        # --- LINHA 2: GPU (Uso %, VRAM, Temperatura) ---
        gpu_list=0
        gpu_stats
        gpu_load_change
        vram
        gpu_temp

        # --- LINHA 3: FPS e Métricas de Frametime ---
        fps
        fps_color_change
        fps_metrics=avg,0.01,0.001

        # --- LINHA 4: Gráfico de Frametime ---
        frame_timing

        # --- Limites de FPS e VSync (derivado de hostMonitor.refresh) ---
        fps_limit=${fpsLimits}
        fps_limit_method=late
        show_fps_limit=1

        # --- Bateria / Gamepad ---
        device_battery=gamepad

        # --- Atalhos de Interação ---
        toggle_hud=Shift_R+F12
        toggle_hud_position=Shift_R+F11
        toggle_fps_limit=Shift_L+F1
        toggle_preset=Shift_R+F10
        toggle_logging=Shift_L+F2
        output_folder=${config.home.homeDirectory}/.local/share/goverlay

        # --- Blacklist ---
        blacklist=zenity,protonplus,lsfg-vk-ui,bazzar,gnome-calculator,pamac-manager,lact,ghb,bitwig-studio,ptyxis,yumex,kwin_wayland,kwin_x11,plasmashell,startplasma-wayland,plasmalogin,kded6,ksmserver

        # --- Cores Integradas ao Tema Stylix (Tokyo Night) ---
        gpu_text=GPU
        cpu_text=CPU
        gpu_color=${c.base0B}
        cpu_color=${c.base0D}
        vram_color=${c.base0C}
        ram_color=${c.base0E}
        engine_color=${c.base0E}
        wine_color=${c.base0E}
        frametime_color=${c.base0B}
        text_color=${c.base05}
        background_color=${c.base00}
        battery_color=${c.base0B}
        horizontal_separator_color=${c.base05}
        media_player_color=${c.base05}
        media_player_format={title};{artist};{album}

        # --- Escalas de Cores de Carga e FPS ---
        fps_value=30,60
        fps_color=${c.base08},${c.base0A},${c.base0B}
        gpu_load_value=60,90
        gpu_load_color=${c.base0B},${c.base0A},${c.base08}
        cpu_load_value=60,90
        cpu_load_color=${c.base0B},${c.base0A},${c.base08}
      '';
    };
}
