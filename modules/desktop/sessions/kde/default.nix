{ inputs, ... }:
{
  flake.modules.nixos.desktop-kde =
    { pkgs, ... }:
    {
      imports = [ inputs.kiri.nixosModules.default ];

      programs.kiri.enable = true;

      services = {
        desktopManager.plasma6.enable = true;
        displayManager.plasma-login-manager.enable = true;
        accounts-daemon.enable = true;
      };

      programs.kdeconnect.enable = true;

      environment = {
        systemPackages = with pkgs; [
          kdePackages.ark
          kdePackages.dolphin
          kdePackages.kio
          kdePackages.kio-admin
          kdePackages.kio-extras
          kdePackages.kio-fuse
          kdePackages.kio-gdrive
          kdePackages.partitionmanager
          kdePackages.plasma-integration
          kdePackages.qtsvg
          kdePackages.filelight
          kdePackages.qtmultimedia
          kdePackages.kcalc
          kdePackages.krdp
          kdePackages.accounts-qt
          kdePackages.kweathercore
          kdePackages.plasma-browser-integration
          kdePackages.audiocd-kio
          kdePackages.kaccounts-providers
          kdePackages.kaccounts-integration
          kdePackages.signond
          kdePackages.signon-kwallet-extension
          kdePackages.qtwebengine
        ];

        etc."xdg/menus/applications.menu".source =
          "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";

        plasma6.excludePackages = with pkgs.kdePackages; [
          elisa
        ];
      };
    };
  flake.modules.homeManager.desktop-kde =
    { pkgs, ... }:
    let
      geometryChange = pkgs.kwin-script-geometry-change;
    in
    {
      home = {
        packages = [
          geometryChange
          pkgs.plasma-panel-colorizer
        ];

        file = {
          ".local/share/kwin/effects/kwin4_effect_geometry_change" = {
            source = "${geometryChange}/share/kwin/effects/kwin4_effect_geometry_change";
            recursive = true;
          };
        };
      };

      dconf = {
        enable = true;
        settings."org/gnome/desktop/wm/preferences".button-layout = ":minimize,maximize,close";
      };

      gtk = {
        gtk3.extraConfig.gtk-decoration-layout = ":minimize,maximize,close";
        gtk4.extraConfig.gtk-decoration-layout = ":minimize,maximize,close";
      };
      stylix.targets.kde = {
        useWallpaper = true;
        plasmaWorkspacePackage = pkgs.kdePackages.plasma-workspace;
      };
    };
}
