{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  jovian.steam = {
    enable = true;
    autoStart = true;
    user = "gui";
    desktopSession = "niri";
  };
  programs.gamescope.enable = lib.mkForce false;

}
