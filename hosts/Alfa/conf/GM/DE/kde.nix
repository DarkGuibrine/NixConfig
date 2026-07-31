{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:

{
  ## Ativar ambiente gráfico KDE Plasma 6 e gerenciador de login
  services = {
    desktopManager.plasma6.enable = true;
    displayManager.plasma-login-manager.enable = true;
  };

  programs.kdeconnect.enable = true;

  environment.systemPackages = with pkgs; [
    kdePackages.partitionmanager
    kdePackages.filelight
    kdePackages.qtmultimedia
    kdePackages.kcalc
    kdePackages.krdp
    kdePackages.accounts-qt
    kdePackages.kweathercore
    kdePackages.plasma-browser-integration
    ## Dolphin & KIO
    kdePackages.kio
    kdePackages.kio-fuse
    kdePackages.kio-admin
    kdePackages.kio-extras
    kdePackages.kio-gdrive
    kdePackages.audiocd-kio
    kdePackages.kaccounts-providers
    kdePackages.kaccounts-integration
    kdePackages.signond
    kdePackages.signon-kwallet-extension
    kdePackages.qtwebengine
  ];

  services.accounts-daemon.enable = true;
  security.pam.services.kwallet.enable = true;

  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    # konsole
    elisa
  ];

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.kdePackages.xdg-desktop-portal-kde ];
    config.common.default = "*";
  };

}
