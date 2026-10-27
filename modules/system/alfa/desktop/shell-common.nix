{ config, lib, ... }:
let
  shellDesktops = [
    "niri"
    "umbriel"
    "hyprland"
    "mango"
  ];
in
{
  hosts.Alfa.nixos = lib.mkIf (builtins.elem config.desktop shellDesktops) (
    {
      config,
      inputs,
      pkgs,
      ...
    }:
    {
      imports = [ inputs.noctalia-greeter.nixosModules.default ];

      security.polkit.enable = true;
      services.dbus.enable = true;

      programs.xwayland.enable = true;
      programs.kdeconnect.enable = true;

      services.gnome.gnome-keyring.enable = true;
      security.pam.services.greetd.enableGnomeKeyring = true;
      programs.seahorse.enable = true;

      environment.systemPackages = [ pkgs.dux-gop ];

      services.displayManager.noctalia-greeter = {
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
    }
  );

  hosts.Alfa.home = lib.mkIf (builtins.elem config.desktop shellDesktops) {
    home.sessionVariables = {
      NIXOS_OZONE_WL = "1";
      PROTON_ENABLE_WAYLAND = "1";
      DXVK_HDR = "1";
      ELECTRON_OZONE_PLATFORM_HINT = "auto";
      SDL_VIDEODRIVER = "wayland";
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
}
