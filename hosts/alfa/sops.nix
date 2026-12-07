{ lib, ... }:
let
  secretsFile = ../../secrets/alfa.yaml;
in
{
  flake.modules.nixos.alfa =
    { config, ... }:
    let
      tackToken = config.sops.secrets."github/tack_token".path;
    in
    {
      sops = {
        # Ativa automaticamente o arquivo padrão quando `secrets/alfa.yaml` existe
        defaultSopsFile = lib.mkIf (builtins.pathExists secretsFile) secretsFile;

        # Secret do GitHub para o `tack` (evita o rate limit da API).
        secrets."github/tack_token" = {
          owner = "gui";
          group = "users";
          mode = "0400";
        };

        # Chave do storage cifrado do Noctalia (clipboard/notificações/calendário).
        secrets."noctalia/storage_key" = {
          owner = "gui";
          group = "users";
          mode = "0400";
        };
      };

      shell.ghTokenFile = tackToken;
    };
}
