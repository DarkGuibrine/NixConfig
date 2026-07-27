{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{
  imports = [
  ];
  ## configuraçao da steam

  programs = {
    steam = {
      enable = true;
      package = pkgs.millennium-steam;
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
      localNetworkGameTransfers.openFirewall = true;
      extraPackages = with pkgs; [
          mangohud_git
          kdePackages.breeze
        ];
    };
    gamemode.enable = true;
  };

  nixpkgs.overlays = [ inputs.millennium.overlays.default ];

}
