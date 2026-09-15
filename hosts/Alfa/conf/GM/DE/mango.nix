{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  programs.mango = {
    enable = true;
  };

  environment.systemPackages = with pkgs; [
    # grim
    # slurp
    # wl-clipboard
    # wayfreeze
    slurp
    #
  ];

  services.displayManager.noctalia-greeter = {
    enable = true;
    settings = {
      session.default = "mango";
      keyboard.layout = "us";
    };
  };

  # Config do portal wlr: define a saída para o screencast, sem depender de um
  # chooser interativo (wofi/rofi/bemenu) que não está instalado.
  xdg.portal = {
    config.mango = {
      "org.freedesktop.impl.portal.Secret" = lib.mkForce [ "gnome-keyring" ];
      "org.freedesktop.impl.portal.ScreenCast" = lib.mkForce [ "wlr" ];
      "org.freedesktop.impl.portal.Screenshot" = lib.mkForce [ "wlr" ];
      "org.freedesktop.impl.portal.Inhibit" = lib.mkForce [ ];
    };
  };

  xdg.portal.wlr = {
    enable = true;
    settings.screencast = {
      chooser_type = "none";
      output_name = "DP-1";
    };
  };

  services.greetd = {
    settings = {
      initial_session = {
        command = "mango";
        user = "gui"; # auto-login on first start, no password required
      };
    };
  };

  imports = [
    inputs.mangowm.nixosModules.mango
    inputs.noctalia-greeter.nixosModules.default
    ./noctalia.nix
  ];

}
