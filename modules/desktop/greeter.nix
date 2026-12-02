# Sessão gráfica sobre greetd + Noctalia; o comando de sessão vem de cada compositor.
{
  lib,
  ...
}:
{
  nixos.desktop-greeter =
    {
      config,
      hostMonitor,
      hostUser,
      inputs,
      pkgs,
      ...
    }:
    {
      imports = [ inputs.noctalia-greeter.nixosModules.default ];

      security = {
        polkit.enable = true;
        pam.services.greetd.enableGnomeKeyring = true;
      };

      programs = {
        xwayland.enable = true;
        kdeconnect.enable = true;
        seahorse.enable = true;
      };

      environment.systemPackages = [ pkgs.dux-gop ];

      services = {
        dbus.enable = true;
        gnome.gnome-keyring.enable = true;

        # Autologin na inicialização; ao encerrar a sessão, cai no noctalia-greeter (default_session).
        greetd.settings.initial_session.user = lib.mkDefault hostUser;

        displayManager.noctalia-greeter = {
          enable = true;
          passwordless-sync-users = [ hostUser ];
          settings = {
            user.default = hostUser;
            keyboard = {
              layout = "us";
              variant = "altgr-intl";
              numlock = true;
            };
            cursor = {
              theme = config.stylix.cursor.name;
              size = config.stylix.cursor.size;
              path = config.stylix.cursor.package;
            };
            output = {
              inherit (hostMonitor) name width height;
              refresh_rate = hostMonitor.refresh;
            };
            # Sem atividade por 2 min o greeter apaga as saídas.
            idle.timeout = 120;
            # Sem `wallpaper`/`theme_mode`: `greeter.toml` vence o `sync.toml`.
            appearance = {
              scheme = "Synced";
              font_family = config.stylix.fonts.sansSerif.name;
            };
          };
        };
      };
    };

  # Desktops com display manager próprio usam autologin em vez do greetd.
  nixos.desktop-autologin = { hostUser, ... }: {
    services.displayManager.autoLogin = {
      enable = true;
      user = hostUser;
    };
  };
}
