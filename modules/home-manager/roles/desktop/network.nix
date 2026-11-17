{
  roles.desktop.home =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.proton-vpn ];

      services.syncthing.enable = true;
    };
}
