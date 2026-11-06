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

  config.hosts.Alfa = {
    nixos = lib.mkIf isShellDesktop (
      {
        config,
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
            passwordless-sync-users = [ "gui" ];
            settings = {
              user.default = "gui";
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
                name = "DP-1";
                width = 1920;
                height = 1080;
                refresh_rate = 144;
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
        LANGUAGE = "en_US:en";
        LC_MESSAGES = "en_US.UTF-8";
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
