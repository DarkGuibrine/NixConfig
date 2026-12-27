# Noctalia: pacote, systemd, deps de plugin e plugins pinados (shell/bar/services/lockscreen/palette).
{ inputs, lib, ... }:
{
  flake.modules.nixos.desktop-noctalia =
    { pkgs, ... }:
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

      nix.settings = {
        substituters = [ "https://noctalia.cachix.org?priority=40" ];
        trusted-public-keys = [
          "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
        ];
      };
    };
  flake.modules.homeManager.desktop-noctalia =
    {
      config,
      lib,
      osConfig,
      pkgs,
      ...
    }:
    let
      isUmbriel = osConfig.host.desktop == "umbriel";
      storageKeyFile = osConfig.sops.secrets."noctalia/storage_key".path;
    in
    {
      imports = [ inputs.noctalia.homeModules.default ];

      home = {
        sessionVariables.TERMINAL = "kitty";
        packages = with pkgs; [ wl-clipboard ];
      };

      services.wl-clip-persist = {
        enable = true;
        clipboardType = "regular";
      };

      # Daemon do ydotool (plugin Auto Clicker): sem root, escreve em /dev/uinput.
      # Cliente e daemon usam o mesmo default: $XDG_RUNTIME_DIR/.ydotool_socket.
      systemd.user.services.ydotoold = {
        Unit = {
          Description = "ydotool daemon (virtual input via /dev/uinput)";
          PartOf = [ "default.target" ];
        };
        Service = {
          ExecStart = "${pkgs.ydotool}/bin/ydotoold --socket-path=%t/.ydotool_socket --socket-perm=0600";
          Restart = "always";
          RestartSec = 2;
        };
        Install.WantedBy = [ "default.target" ];
      };

      # O módulo do Noctalia gera `Before=graphical-session.target`, mas o alvo de
      # sessão do Umbriel já vem `After=graphical-session.target` (BindsTo), o que
      # fecha um ciclo de ordenação: o systemd resolve descartando o start do
      # serviço e a shell não sobe no login. Antes do alvo de autostart o efeito
      # prático é o mesmo (barra pronta antes dos apps) e o ciclo desaparece.
      systemd.user.services.noctalia.Unit.Before = lib.mkForce [ "xdg-desktop-autostart.target" ];

      programs.noctalia = {
        enable = true;
        systemd.enable = true;

        # Dependências de plugins/hooks no PATH do próprio binário.
        extraPackages = with pkgs; [
          ffmpeg-headless
          gpu-screen-recorder
          linux-wallpaperengine
          slurp
          ydotool
        ];

        settings = {
          # `official` vem do flake; nada auto-atualiza (versão segue o lock).
          plugins = {
            enabled = [
              "amirfarzamnia/autoclicker"
              "icefish/phone-connect"
              "noctalia/screen_recorder"
              "srounce/systemd"
              "tadomika_ari/w-engine"
              "zumik3-del/opencode-go-usage"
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
                kind = "path";
                location = "${inputs.noctalia-community-plugins}";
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

          storage = {
            key_source = "file";
            key_file = storageKeyFile;
          };
        };
      };
    };
}
