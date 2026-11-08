{ config, lib, ... }:
{
  roles.desktop.nixos =
    { pkgs, ... }:
    {
      environment = {
        systemPackages = with pkgs.kdePackages; [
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
        ];

        etc."xdg/menus/applications.menu" = lib.mkIf (config.desktop != "kde") {
          source = "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";
        };
      };
    };
}
