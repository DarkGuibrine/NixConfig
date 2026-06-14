{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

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

  ## Configuraçoes do LACT
  environment.systemPackages = with pkgs; [ lact ];
  systemd.services.lact = {
    description = "GPU Control Daemon";
    after = [ "multi-user.target" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.lact}/bin/lact daemon";
    };
    enable = true;
  };

  ## Fontes
  fonts.fontDir.enable = true;
  fonts.fontconfig.enable = true;
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.ubuntu-mono
    nerd-fonts.ubuntu-sans
    nerd-fonts.dejavu-sans-mono
    nerd-fonts.fira-code
    nerd-fonts.overpass
    noto-fonts
    liberation_ttf
    dejavu_fonts
  ];

  ## OpenRGB
  services.hardware.openrgb = {
    enable = true;
    motherboard = "amd";
    package = pkgs.openrgb-with-all-plugins; # enable all plugins
  };
}
