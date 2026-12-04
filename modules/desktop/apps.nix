_: {
  nixos.desktop-apps =
    { pkgs, ... }:
    {
      # No perfil `desktop`, o Starship fica no Home Manager (integrado ao Stylix)
      programs = {
        starship.enable = false;
        fish.shellAliases = {
          gs = "git status -s";
        };
      };

      environment = {
        systemPackages =
          with pkgs;
          [
            glib.bin
            kdePackages.kdenlive
            loupe
            nvme-cli
            xapp
            keyguard
            wl-clicker
          ]
          ++ (with pkgs.kdePackages; [
            ark
            dolphin
            kio
            kio-admin
            kio-extras
            kio-fuse
            kio-gdrive
            partitionmanager
            plasma-integration
            qtsvg
          ]);

        # Compositores que não são Plasma precisam do menu KDE para os apps Qt.
        etc."xdg/menus/applications.menu".source =
          "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";
      };
    };
}
