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

  services.greetd = {
    enable = true;
    settings = {
      initial_session = {
        command = "mango";
        user = "gui"; # auto-login on first start, no password required
      };
      default_session = {
        command = "${pkgs.greetd.tuigreet}/bin/tuigreet --cmd mango";
        user = "greeter";
      };
    };
  };

  environment.systemPackages = with pkgs; [
    grim
    slurp
    wl-clipboard
    wayfreeze
  ];

  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gnome
      pkgs.xdg-desktop-portal-gtk
      pkgs.xdg-desktop-portal-wlr
    ];
    config.common.default = "*";
  };

  imports = [
    inputs.mangowm.nixosModules.mango
    ./noctalia.nix
  ];

  mods = {
    thunar.enable = true;
    flakePath = "/etc/nixos";
  };

}
