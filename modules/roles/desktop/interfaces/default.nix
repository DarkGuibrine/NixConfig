{ config, lib, ... }:
let
  shellDesktops = [
    "niri"
    "umbriel"
    "hyprland"
    "mango"
  ];
  isShellDesktop = builtins.elem config.desktop shellDesktops;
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

  config.roles.desktop = {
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
        PROTON_ENABLE_WAYLAND = "1";
        DXVK_HDR = "1";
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
