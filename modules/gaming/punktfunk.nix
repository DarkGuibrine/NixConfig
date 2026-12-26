{ inputs, lib, ... }:
{
  flake.modules.nixos.gaming =
    { config, ... }:
    let
      user = config.host.user;
    in
    {
      imports = [ inputs.punktfunk.nixosModules.default ];

      services.punktfunk.host = {
        enable = true;
        users = [ user ];
        openFirewall = true;
        desktopSession = true;
        # Umbriel gera saída virtual só em 8 bits (sem HDR); evita compilar gamescope do fonte.
        gamescopeHdr = false;
        settings = {
          RUST_LOG = "info";
          PUNKTFUNK_IPV6 = true;
          PUNKTFUNK_LIBRARY_ART_ROOTS = lib.concatStringsSep ":" [
            "/home/${user}"
            "/run/current-system/sw/share/icons"
            "/run/current-system/sw/share/pixmaps"
            "/etc/profiles/per-user/${user}/share/icons"
            "/var/lib/flatpak"
          ];
        };
      };

      # Lançadores instalados pelo Home Manager (Heroic, Faugus, Hydra) vivem no perfil do usuário.
      systemd.user.services.punktfunk-host.path = [ "/etc/profiles/per-user/${user}" ];
    };
}
