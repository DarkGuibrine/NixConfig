# Features base de desktop (NixOS + Home Manager): flatpak nativo, locale, rede,
# shell Wayland, kitty, mídia e Zen Browser.
{ inputs, ... }:
{
  flake.modules.nixos.desktop =
    { pkgs, ... }:
    {
      services = {
        flatpak.enable = true;

        xserver.xkb = {
          layout = "us";
          variant = "altgr-intl";
        };

        netbird.clients.default.ui.enable = true;
      };

      i18n.extraLocaleSettings = {
        LC_ADDRESS = "pt_BR.UTF-8";
        LC_IDENTIFICATION = "pt_BR.UTF-8";
        LC_MEASUREMENT = "pt_BR.UTF-8";
        LC_MONETARY = "pt_BR.UTF-8";
        LC_NAME = "pt_BR.UTF-8";
        LC_NUMERIC = "pt_BR.UTF-8";
        LC_PAPER = "pt_BR.UTF-8";
        LC_TELEPHONE = "pt_BR.UTF-8";
        LC_TIME = "pt_BR.UTF-8";
      };

      console.keyMap = "us";

      networking = {
        networkmanager.enable = true;
        firewall = {
          interfaces.wt0.allowedTCPPorts = [ 22 ];
          allowedTCPPorts = [ 22000 ];
          allowedUDPPorts = [
            21027
            22000
          ];
        };
      };

      programs.localsend = {
        enable = true;
        openFirewall = true;
      };

      environment.systemPackages = with pkgs; [
        freerdp
        sshfs
      ];
    };

  flake.modules.homeManager.desktop =
    { lib, pkgs, ... }:
    {
      imports = [ inputs.zen-browser.homeModules.default ];

      home = {
        sessionVariables = {
          NIXOS_OZONE_WL = "1";
          ELECTRON_OZONE_PLATFORM_HINT = "auto";
          # wayland,x11 prefere Wayland nativo, mas faz fallback automático em jogos SDL legados
          SDL_VIDEODRIVER = "wayland,x11";
        };

        # Garante que `themes/noctalia.conf` exista antes da primeira execução do Noctalia.
        activation.ensureKittyNoctaliaTheme = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          run mkdir -p "$HOME/.config/kitty/themes"
          if [ ! -e "$HOME/.config/kitty/themes/noctalia.conf" ]; then
            run touch "$HOME/.config/kitty/themes/noctalia.conf"
          fi
        '';

        packages = with pkgs; [
          jellyfin-desktop
          pear-desktop
          qbittorrent
          cpu-x
          mission-center
        ];
      };

      services.syncthing.enable = true;

      # "Abrir terminal aqui" e apps que usam xdg-terminal-exec.
      xdg.terminal-exec = {
        enable = true;
        settings.default = [ "kitty.desktop" ];
      };

      programs = {
        kitty = {
          enable = true;
          # mkAfter: o `include` do tema do Stylix vem antes deste arquivo.
          extraConfig = lib.mkAfter (builtins.readFile ../assets/kitty.conf);
          settings.clear_all_shortcuts = "yes";
        };

        cava.enable = true;

        # Zero-copy VA-API DMA-BUF direto na GPU Intel Arc B570 em Wayland
        mpv = {
          enable = true;
          config = {
            hwdec = "vaapi";
            hwdec-codecs = "all";
          };
        };

        zen-browser = {
          enable = true;
          profiles."Default Profile" = {
            id = 0;
            isDefault = true;
            path = "bjp5ke27.Default Profile";
            settings = {
              "intl.locale.requested" = "pt-BR";
              "gfx.webrender.all" = true;
              "media.ffmpeg.vaapi.enabled" = true;
              "widget.dmabuf.force-enabled" = true;
            };
          };
        };
      };

      stylix.targets.zen-browser = {
        enableCss = true;
        profileNames = [ "Default Profile" ];
      };
    };
}
