{
  config,
  lib,
  pkgs,
  ...
}:
{
  programs.xfconf.enable = true;

  programs.thunar = {
    enable = true;

    plugins = with pkgs; [
      thunar-archive-plugin
      thunar-vcs-plugin
      thunar-volman
    ];
  };

  services = {
    gvfs.enable = true;
    tumbler.enable = true;
  };

  environment.systemPackages = with pkgs; [
    webp-pixbuf-loader
    nufraw-thumbnailer
    freetype
    ffmpegthumbnailer
    icoextract
    poppler-glib
  ];
}
