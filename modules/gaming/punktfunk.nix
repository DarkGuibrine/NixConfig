_: {
  nixos.gaming =
    { inputs, ... }:
    {
      imports = [ inputs.punktfunk.nixosModules.default ];

      services.punktfunk.host = {
        enable = true;
        users = [ "gui" ];
        openFirewall = true;
        desktopSession = true;
        gamescopeHdr = false;
        settings.RUST_LOG = "info";
      };
    };
}
