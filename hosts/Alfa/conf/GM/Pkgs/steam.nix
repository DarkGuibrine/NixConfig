{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{
  imports = [
    inputs.jovian.nixosModules.default
  ];

  #jovian.steam = {
  #  enable = false;
  #  autoStart = false;
  #  user = "gui";
  #  desktopSession = "mango";
  #};
  programs.gamescope.enable = lib.mkForce false;

  ## configuraçao da steam
  programs = {
    steam = {
      enable = true;
      package = pkgs.millennium-steam;
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
      localNetworkGameTransfers.openFirewall = true;
      extraPackages = with pkgs; [
          mangohud
          kdePackages.breeze
        ];
    };
    gamemode.enable = true;
  };

  nixpkgs.overlays = [ inputs.millennium.overlays.default ];

}
