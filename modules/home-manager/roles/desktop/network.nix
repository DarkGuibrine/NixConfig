{
  home.desktop-network =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.proton-vpn ];

      services.syncthing.enable = true;
    };
}
