{
  config,
  lib,
  pkgs,
  ...
}:
{
  environment.systemPackages = with pkgs; [
    kdePackages.dolphin
    kdePackages.qtsvg # ícones svg
    kdePackages.kio
    kdePackages.kio-fuse # montar remotos via FUSE
    kdePackages.kio-extras # protocolos extras (sftp, fish, ...)
    kdePackages.kio-admin
    kdePackages.kio-gdrive
  ];

  # Corrige o menu "Open With" quando o Dolphin roda fora do Plasma
  environment.etc."xdg/menus/applications.menu".source =
    "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";
}
