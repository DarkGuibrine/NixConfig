{ config, lib, ... }:
{
  hosts.Alfa.nixos =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        kdePackages.dolphin
        kdePackages.qtsvg
        kdePackages.kio
        kdePackages.kio-fuse
        kdePackages.kio-extras
        kdePackages.kio-admin
        kdePackages.kio-gdrive
      ];

      environment.etc."xdg/menus/applications.menu" = lib.mkIf (config.desktop != "kde") {
        source = "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";
      };
    };
}
