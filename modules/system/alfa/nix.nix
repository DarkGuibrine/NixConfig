{ ... }:
{
  hosts.Alfa.nixos =
    {
      config,
      lib,
      inputs,
      ...
    }:
    {
      nix = {
        settings = {
          extra-sandbox-paths = [ "/var/cache/ccache" ];
        };

        nixPath = lib.mapAttrsToList (key: _: "${key}=flake:${key}") config.nix.registry;
        registry = {
          nixpkgs.flake = inputs.nixpkgs;
          home-manager.flake = inputs.home-manager;
        };
      };
      programs = {
        appimage = {
          enable = true;
          binfmt = true;
        };
        ccache.enable = true;
        ccache.cacheDir = "/var/cache/ccache";
      };

      services.flatpak.enable = true;

      nixpkgs.config.problems.handlers.cups.broken = "warn";
    };
}
