# Sessão gráfica sobre greetd + Noctalia; o comando de sessão vem de cada compositor.
{ inputs, lib, ... }:
{
  flake.modules.nixos.desktop-greeter =
    { config, ... }:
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

      services = {
        dbus.enable = true;
        gnome.gnome-keyring.enable = true;

        # Autologin na inicialização; ao encerrar a sessão, cai no noctalia-greeter (default_session).
        greetd.settings.initial_session.user = lib.mkDefault config.host.user;

        displayManager.noctalia-greeter = {
          enable = true;
          passwordless-sync-users = [ config.host.user ];
          settings = {
            user.default = config.host.user;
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
              inherit (config.host.monitor) name width height;
              refresh_rate = config.host.monitor.refresh;
            };
            # Sem atividade por 2 min o greeter apaga as saídas.
            idle.timeout = 120;
            # Sem `wallpaper`/`theme_mode`/`corner_radius_scale`: `greeter.toml` vence o `sync.toml`.
            appearance = {
              scheme = "Synced";
              font_family = config.stylix.fonts.sansSerif.name;
              password_style = "random";
            };
          };
        };
      };
    };

  # Desktops com display manager próprio usam autologin em vez do greetd.
  flake.modules.nixos.desktop-autologin = { config, ... }: {
    services.displayManager.autoLogin = {
      enable = true;
      user = config.host.user;
    };
  };
}
