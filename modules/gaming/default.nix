{ inputs, lib, ... }:
let
  bedrockOnLinux = inputs.bedrock-on-linux.packages.x86_64-linux.bedrock-on-linux;
in
{
  flake.modules.nixos.gaming =
    { config, pkgs, ... }:
    let
      user = config.host.user;
    in
    {
      imports = [
        inputs.aagl.nixosModules.default
        inputs.punktfunk.nixosModules.default
      ];

      # aagl main ainda é 26.11 (sem branch 27.05); reativar quando subir.
      aagl.enableNixpkgsReleaseBranchCheck = false;

      boot = {
        kernelModules = [ "ntsync" ]; # Sincronização NT para Proton / Wine
        kernel.sysctl."kernel.split_lock_mitigate" = 0; # Previne penalidade a split locks em jogos e Wine
      };

      environment.variables = {
        PROTON_ENABLE_NTSYNC = "1";
        WINE_NT_SYNC = "1";
      };

      environment.systemPackages = [
        pkgs.latencydevil
      ];

      programs = {
        steam = {
          enable = true;
          remotePlay.openFirewall = true;
          localNetworkGameTransfers.openFirewall = true;
          extraPackages = with pkgs; [
            mangohud_git
          ];
          extraCompatPackages = with pkgs; [
            proton-ge-bin
            proton-cachyos-bin_edge
          ];
        };

        # Gamemode - I/O e inibidor sob demanda sem interferir no scx_lavd nem no amd-pstate-epp
        gamemode = {
          enable = true;
          enableRenice = false;
          settings.general = {
            renice = 0;
            ioprio = 0;
            inhibit_screensaver = 1;
          };
        };

        gamescope = {
          enable = true;
          package = pkgs.gamescope_git;
          capSysNice = true;
          enableWsi = true;
          args = [
            "--mangoapp"
            "--expose-wayland"
            "--adaptive-sync"
          ];
        };

        anime-game-launcher.enable = true;
        anime-games-launcher.enable = true;
      };

      services.punktfunk.host = {
        enable = true;
        users = [ user ];
        openFirewall = true;
        desktopSession = true;
        # Umbriel gera saída virtual só em 8 bits (sem HDR); evita compilar gamescope do fonte.
        gamescopeHdr = false;
        settings = {
          RUST_LOG = "info";
          PUNKTFUNK_IPV6 = true;
          PUNKTFUNK_LIBRARY_ART_ROOTS = lib.concatStringsSep ":" [
            "/home/${user}"
            "/run/current-system/sw/share/icons"
            "/run/current-system/sw/share/pixmaps"
            "/etc/profiles/per-user/${user}/share/icons"
            "/var/lib/flatpak"
          ];
        };
      };

      # Lançadores instalados pelo Home Manager (Heroic, Faugus, Hydra) vivem no perfil do usuário.
      systemd.user.services.punktfunk-host.path = [ "/etc/profiles/per-user/${user}" ];
    };
  flake.modules.homeManager.gaming =
    {
      osConfig,
      config,
      pkgs,
      ...
    }:
    let
      c = config.lib.stylix.colors;
      fpsLimits = lib.concatStringsSep "," (
        lib.unique [
          "0"
          (toString osConfig.host.monitor.refresh)
          "120"
          "60"
        ]
      );
    in
    {
      home.packages =
        with pkgs;
        [
          faugus-launcher
          heroic
          hydralauncher
          optiscaler-client
          prismlauncher
          protonplus
          ryubing
          vinegar
        ]
        ++ [ bedrockOnLinux ];

      programs.mangohud = {
        enable = true;
        package = pkgs.mangohud_git;
      };

      # Com legacy_layout=0, o MangoHud renderiza as métricas rigorosamente na ordem
      # em que aparecem no arquivo. Usamos xdg.configFile com lib.mkForce para evitar
      # que o Home Manager ordene os atributos alfabeticamente.
      xdg.configFile."MangoHud/MangoHud.conf".text = lib.mkForce ''
        legacy_layout=0
        no_display=1

        background_alpha=0.0
        alpha=1.0
        font_size=22
        font_size_text=22
        font_scale=1.0
        text_outline=1
        text_outline_color=${c.base00}
        position=top-left
        round_corners=8

        cpu_stats
        cpu_load_change
        cpu_temp
        ram

        gpu_list=0
        gpu_stats
        gpu_load_change
        vram
        gpu_temp

        fps
        fps_color_change
        fps_metrics=avg,0.01,0.001

        frame_timing

        fps_limit=${fpsLimits}
        fps_limit_method=late
        show_fps_limit=1

        device_battery=gamepad

        toggle_hud=Shift_R+F12
        toggle_hud_position=Shift_R+F11
        toggle_fps_limit=Shift_L+F1
        toggle_preset=Shift_R+F10
        toggle_logging=Shift_L+F2
        output_folder=${config.home.homeDirectory}/.local/share/goverlay

        blacklist=zenity,protonplus,lsfg-vk-ui,bazzar,gnome-calculator,pamac-manager,lact,ghb,bitwig-studio,ptyxis,yumex,kwin_wayland,kwin_x11,plasmashell,startplasma-wayland,plasmalogin,kded6,ksmserver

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

        fps_value=30,60
        fps_color=${c.base08},${c.base0A},${c.base0B}
        gpu_load_value=60,90
        gpu_load_color=${c.base0B},${c.base0A},${c.base08}
        cpu_load_value=60,90
        cpu_load_color=${c.base0B},${c.base0A},${c.base08}
      '';
    };
}
