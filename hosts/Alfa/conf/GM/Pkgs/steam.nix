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
    desktopSession = "mango";
  };
  programs.gamescope.enable = lib.mkForce false;

  ## configuraçao da steam
  programs = {
    steam = {
      enable = true;
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
      localNetworkGameTransfers.openFirewall = true;
    };
    gamemode.enable = true;
  };

}
