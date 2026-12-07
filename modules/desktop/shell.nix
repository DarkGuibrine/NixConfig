_: {
  flake.modules.homeManager.desktop-shell = {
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

    # "Abrir terminal aqui" e apps que usam xdg-terminal-exec.
    xdg.terminal-exec = {
      enable = true;
      settings.default = [ "kitty.desktop" ];
    };
  };
}
