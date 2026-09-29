# Vaultwarden nativo.
#
# O módulo do nixpkgs roda o vaultwarden em container, mas gerenciado pelo
# systemd: a config vem do Nix em vez de imagem solta, e o estado fica em
# /var/lib/vaultwarden.
#
# O ADMIN_TOKEN não vai para o Nix store: fica no environmentFile.
{
  lib,
  config,
  ...
}:

let
  inherit (lib) mkIf;
  cfg = config.selfHost;
  secrets = n: "${cfg.secretsDir}/${n}";
in
{
  config.hosts.omega.nixos = mkIf cfg.enable.vaultwarden {
    services.vaultwarden = {
      enable = true;
      dbBackend = "sqlite";

      environmentFile = [ (secrets "vaultwarden.env") ];

      config = {
        DOMAIN = "https://vault.darkgui.com.br/";
        SIGNUPS_ALLOWED = false;

        # Só o nginx local fala com ele.
        ROCKET_ADDRESS = "127.0.0.1";
        ROCKET_PORT = 8222;
      };
    };
  };
}
