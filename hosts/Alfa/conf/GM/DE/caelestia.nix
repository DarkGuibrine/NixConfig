{ pkgs, inputs, ... }:
{
  imports = [
    ./hyprland.nix
    inputs.noctalia-greeter.nixosModules.default
  ];

  # Deps recomendadas do Caelestia shell
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;

  services.udev.packages = [ pkgs.ddcutil ];
  environment.systemPackages = [ pkgs.ddcutil ];

  services.displayManager.noctalia-greeter = {
    enable = true;
    settings = {
      session.default = "hyprland-uwsm";
      user.default = "gui";
      keyboard.layout = "us";
    };
  };

  services.greetd.settings.initial_session = {
    command = "uwsm start hyprland-uwsm.desktop";
    user = "gui";
  };
}
