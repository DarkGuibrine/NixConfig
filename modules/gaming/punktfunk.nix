{ inputs, ... }:
{
  flake.modules.nixos.gaming = { config, ... }: {
    imports = [ inputs.punktfunk.nixosModules.default ];

    services.punktfunk.host = {
      enable = true;
      users = [ config.host.user ];
      openFirewall = true;
      desktopSession = true;
      gamescopeHdr = false;
      settings.RUST_LOG = "info";
    };
  };
}
