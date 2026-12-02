# Sessão gráfica dos compositores que rodam sobre greetd + Noctalia.
# O comando de sessão é declarado por cada compositor (`nixos.desktop-<wm>`);
# aqui ficam apenas as peças comuns a todos eles.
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
            # Sem atividade por 2 min, o greeter apaga as saídas (qualquer tecla
            # reacende). `0` desativaria.
            idle.timeout = 120;
            # Omitimos `wallpaper` e `theme_mode` aqui porque `greeter.toml` tem
            # precedência sobre `sync.toml`; assim o `greeter_sync.auto_sync` do
            # Noctalia sincroniza papel de parede e modo claro/escuro dinamicamente.
            appearance = {
              scheme = "Synced";
              font_family = config.stylix.fonts.sansSerif.name;
            };
          };
        };
      };
    };

  # Desktops com display manager próprio (GDM, SDDM, cosmic-greeter) usam
  # autologin em vez do greetd.
  nixos.desktop-autologin = { hostUser, ... }: {
    services.displayManager.autoLogin = {
      enable = true;
      user = hostUser;
    };
  };
}
