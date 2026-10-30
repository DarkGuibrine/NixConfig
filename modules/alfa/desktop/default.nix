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
            settings = {
              user.default = "gui";
              keyboard.layout = "us";
              appearance = {
                theme_mode = "dark";
                font_family = config.stylix.fonts.sansSerif.name;
                wallpaper = {
                  path = "${config.stylix.image}";
                  fill_mode = "crop";
                };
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
