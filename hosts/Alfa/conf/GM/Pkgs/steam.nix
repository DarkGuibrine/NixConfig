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
      extraCompatPackages = with inputs.nix-packages.packages.${pkgs.stdenv.hostPlatform.system}; [
        dwproton
        proton-cachyos-v3
        ];
    };
    gamemode.enable = true;
  };

  nixpkgs.overlays = [ inputs.millennium.overlays.default ];

}
