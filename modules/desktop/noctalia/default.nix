# Núcleo do Noctalia: pacote, serviço systemd, dependências de runtime,
# plugins e chave do armazenamento cifrado.
# O restante da configuração é dividido por superfície:
#   shell.nix     -> `[shell]` / `[accessibility]`
#   bar.nix       -> `[bar.*]`, `[dock]`, `[widget.*]`, `[desktop_widgets]`
#   services.nix  -> notificações, OSD, idle, calendário, brilho, hooks
#   lockscreen.nix-> `[lockscreen_widgets]`, `[lockscreen]`
#   palette.nix   -> `[theme]`, `[wallpaper]`, `[backdrop]`, custom palettes
{ lib, ... }:
{
  nixos.desktop-noctalia =
    {
      inputs,
      pkgs,
      ...
    }:
    {
      imports = [ inputs.noctalia.nixosModules.default ];

      programs.noctalia = {
        enable = true;
        recommendedServices.enable = true;
      };

      services = {
        power-profiles-daemon.enable = lib.mkDefault true;
        upower.enable = true;
        udev.packages = [ pkgs.ddcutil ];
      };

      environment.systemPackages = [ pkgs.ddcutil ];
    };
  home.desktop-noctalia =
    {
      config,
      hostDesktop,
      inputs,
      pkgs,
      ...
    }:
    let
      isUmbriel = hostDesktop == "umbriel";

      # Chave mestra do armazenamento cifrado (clipboard, histórico de
      # notificações e cache do calendário). `null` mantém o Secret Service
      # (keyring) como fonte. Para provisionar por sops-nix:
      #   1. sops secrets/alfa.yaml   -> noctalia/storage_key = <64 hex chars>
      #      (umask 077; head -c 32 /dev/urandom | xxd -p -c 64)
      #   2. declarar `sops.secrets."noctalia/storage_key"` no host
      #   3. trocar o valor abaixo por "/run/secrets/noctalia/storage_key"
      # Trocar a chave NÃO migra os dados existentes: use "Recover Private
      # Storage" nas Settings se a chave antiga for perdida.
      storageKeyFile = null;
    in
    {
      imports = [ inputs.noctalia.homeModules.default ];

      home = {
        sessionVariables.TERMINAL = "kitty";

        # Utilidades de clipboard no terminal (wl-copy/wl-paste). As demais
        # dependências de plugin/hook ficam em `programs.noctalia.extraPackages`.
        packages = with pkgs; [ wl-clipboard ];
      };

      # Mantém conteúdo copiado no Wayland disponível após fechar o app de origem
      services.wl-clip-persist = {
        enable = true;
        clipboardType = "regular";
      };

      programs.noctalia = {
        enable = true;
        systemd.enable = true;

        # PATH do próprio Noctalia (wrapper), válido mesmo quando o shell não é
        # iniciado pelo systemd user manager. Dependências de runtime de hooks,
        # plugins e post-hooks de templates:
        # - ffmpeg-headless: miniaturas/cores de vídeo (tadomika_ari/w-engine)
        #                    e pós-processamento do screen recorder
        # - jq: post-hooks de antigravity, pear-desktop e fastfetch
        # - linux-wallpaperengine: plugin tadomika_ari/w-engine
        # - slurp: captura de região do noctalia/screen_recorder
        extraPackages = with pkgs; [
          ffmpeg-headless
          jq
          linux-wallpaperengine
          slurp
        ];

        settings = {
          # Plugin oficial e comunitário: a fonte `official` vem do flake
          # (`inputs.noctalia-plugins`, pinado no `.tack`), então a versão dos
          # plugins acompanha o lock e o rollback. A fonte comunitária continua
          # em git; `auto_update = "none"` mantém ambos fora de updates
          # automáticos (atualize sob demanda: `noctalia msg plugins update`).
          plugins = {
            enabled = [
              "icefish/phone-connect"
              "noctalia/screen_recorder"
              "tadomika_ari/w-engine"
            ]
            ++ lib.optional isUmbriel "noctalia/umbriel-companion";
            auto_update = "none";
            source = [
              {
                name = "official";
                kind = "path";
                location = "${inputs.noctalia-plugins}";
                enabled = true;
              }
              {
                name = "community";
                kind = "git";
                location = "https://github.com/noctalia-dev/community-plugins";
                enabled = true;
              }
            ];
          };

          plugin_settings = {
            "noctalia/screen_recorder" = {
              audio_codec = "aac";
              audio_source = "both";
              color_range = "full";
              directory = "${config.home.homeDirectory}/Vídeos";
              hide_inactive = true;
              replay_enabled = true;
              video_source = "focused";
            };
            "icefish/phone-connect" = {
              state_update_interval = 30;
              enable_charging_animation = true;
              show_device_name = false;
              battery_display = "hidden";
              language = "en";
              enable_clipboard_action = true;
              panel_placement = "attached";
            };
          };
        }
        // lib.optionalAttrs (storageKeyFile != null) {
          storage = {
            key_source = "file";
            key_file = storageKeyFile;
          };
        };
      };
    };
}
