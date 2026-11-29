_: {
  nixos.desktop-network =
    { pkgs, ... }:
    {
      networking = {
        networkmanager.enable = true;
        firewall = {
          interfaces.wt0.allowedTCPPorts = [ 22 ];
          allowedTCPPorts = [ 22000 ];
          allowedUDPPorts = [
            21027
            22000
          ];
        };
      };

      programs.localsend = {
        enable = true;
        openFirewall = true;
      };

      services.netbird.ui.enable = true;

      environment.systemPackages = with pkgs; [
        freerdp
        sshfs
      ];
    };
  home.desktop-network =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.proton-vpn ];

      services.syncthing.enable = true;
    };
}
