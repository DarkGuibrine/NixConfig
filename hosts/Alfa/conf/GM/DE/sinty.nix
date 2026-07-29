{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  programs.singularity-desktop = {
    enable = true;

    # Optional: you can also exclude bundled applications from the system profile.
    excludePackages = with pkgs; [
      singularity-calculator
      singularity-music
      singularity-store
    ];

    greeter = {
      enable = true; # Enables the singularity greeter (default = false)
      background = /home/gui/Downloads/Fotos/Wallpaper/1004646.jpg; # You can also customize greetd by replacing the default background image (default = stock wallpaper)
    };
  };


  environment.systemPackages = with pkgs; [

  ];

  imports = [
    inputs.singularity-desktop.nixosModules.singularity-desktop
  ];

}
