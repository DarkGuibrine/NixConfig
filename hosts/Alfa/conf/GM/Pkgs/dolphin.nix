{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  environment.systemPackages = with pkgs; [
    kdePackages.dolphin
    kdePackages.qtsvg
    kdePackages.kio
    kdePackages.kio-fuse
    kdePackages.kio-extras
    kdePackages.ffmpegthumbs
    kdePackages.kimageformats
    icoutils
    libappimage
  ];

}
