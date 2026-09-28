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

          substituters = [
            "https://cache.nixos.org/"
            "https://niri-nix.cachix.org"
            "https://nix.unom.io"
          ]
          ++ (inputs.chaotic.nixConfig.substituters or [ ]);

          trusted-public-keys = [
            "niri-nix.cachix.org-1:SvFtqpDcf7Sm1SMJdby1/+Y+6f3Yt3/3PMcSTKPJNJ0="
            "punktfunk-cache-1:yhOJmHxzg6tzXpxSFzlYn6Pc6r0jHprsWqt8MZC654o="
          ]
          ++ (inputs.chaotic.nixConfig."trusted-public-keys" or [ ]);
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
