{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  ## LACT (módulo nixpkgs: unit com restart + sandbox em vez de ExecStart manual)
  services.lact.enable = true;

  ## Fontes
  fonts.fontDir.enable = true;
  fonts.fontconfig.enable = true;
  fonts.packages = with pkgs; [
    nerd-fonts.ubuntu-mono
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

  ## FWUPD
  services.fwupd.enable = true;
}
