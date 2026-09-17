{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{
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
      extraCompatPackages = with pkgs; [
        proton-ge-bin
        proton-cachyos
      ];
    };
    gamemode.enable = true;
    gamescope = {
      enable = true;
      capSysNice = true;
    };
  };

  nixpkgs.overlays = [ inputs.millennium.overlays.default ];

}
