{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  programs.mango.enable = true;

  services.greetd = {
    enable = true;
    settings = {
      initial_session = {
        command = "mango";
        user = "gui";
      };
      default_session = {
        command = "${pkgs.greetd.tuigreet}/bin/tuigreet --cmd mango";
        user = "greeter";
      };
    };
  };

  imports = [
    inputs.mangowm.nixosModules.mango
  ];

}
