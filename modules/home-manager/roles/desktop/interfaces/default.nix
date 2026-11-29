{ config, lib, ... }:
let
  isShellDesktop = builtins.elem config.desktop [
    "umbriel"
    "hyprland"
    "niri"
    "mango"
  ];
in
{
  home.desktop-shell = lib.mkIf isShellDesktop {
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
}
