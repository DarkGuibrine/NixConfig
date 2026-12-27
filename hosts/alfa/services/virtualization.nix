{
  flake.modules.nixos.alfa =
    { pkgs, ... }:
    {
      virtualisation.waydroid.enable = true;

      # Libera apenas DNS (53) e DHCP (67) na bridge do Waydroid, isolando daemons do host contra APKs Android
      networking.firewall.interfaces.waydroid0 = {
        allowedTCPPorts = [ 53 ];
        allowedUDPPorts = [
          53
          67
        ];
      };

      environment.systemPackages = with pkgs; [
        wine64Packages.staging
        winetricks
        winboat
      ];
    };
}
