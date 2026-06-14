{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{
  imports = [ inputs.jovian.nixosModules.default ];

  jovian.steam = {
    enable = true;
    autoStart = false;
    user = "gui";
    desktopSession = "niri";
  };
  programs.gamescope.enable = lib.mkForce false;

}
