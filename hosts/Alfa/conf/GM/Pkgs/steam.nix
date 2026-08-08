{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{
  imports = [
    inputs.chaotic.vendored.jovian.nixosModules.default
  ];
  ## configuraçao da steam

  jovian = {
    steam.enable = true;
    steam.desktopSession = "niri";
    steam.autoStart = false;
  };

  programs = {
    steam = {
      enable = true;
      package = pkgs.millennium-steam;
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
      localNetworkGameTransfers.openFirewall = true;
      extraPackages = with pkgs; [
        mangohud_git
      ];
    };
    gamemode.enable = true;
  };

  nixpkgs.overlays = [ inputs.millennium.overlays.default ];

}
