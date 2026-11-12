{ config, lib, ... }:
let
  inherit (config) desktop;
  shellSessions = {
    umbriel = "start-umbriel";
    hyprland = "uwsm start hyprland";
    niri = "niri-session";
    mango = "mango";
  };
  isShellDesktop = builtins.hasAttr desktop shellSessions;
in
{
  options.desktop = lib.mkOption {
    type = lib.types.enum [
      "kde"
      "gnome"
      "cosmic"
      "niri"
      "mango"
      "umbriel"
      "hyprland"
    ];
    default = "umbriel";
    description = "Desktop environment / window manager ativo no Alfa.";
  };

  config = lib.mkMerge [
    {
      roles.desktop = {
        nixos = lib.mkIf isShellDesktop (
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
              greetd.settings.initial_session = {
                command = shellSessions.${desktop};
                user = hostUser;
              };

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
                    path = "${config.stylix.cursor.package}";
                  };
                  output = {
                    inherit (hostMonitor) name width height;
                    refresh_rate = hostMonitor.refresh;
                  };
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
          }
        );

        home = lib.mkIf isShellDesktop {
          home.sessionVariables = {
            NIXOS_OZONE_WL = "1";
            ELECTRON_OZONE_PLATFORM_HINT = "auto";
            # wayland,x11 prefere Wayland nativo, mas faz fallback automático em jogos SDL legados
            SDL_VIDEODRIVER = "wayland,x11";
          };

          services.gnome-keyring = {
            enable = true;
            components = [
              "pkcs11"
              "secrets"
              "ssh"
            ];
          };
        };
      };
    }
    (lib.mkIf (!isShellDesktop) {
      roles.desktop.nixos =
        { hostUser, ... }:
        {
          services.displayManager.autoLogin = {
            enable = true;
            user = hostUser;
          };
        };
    })
  ];
}
