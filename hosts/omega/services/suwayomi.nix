{
  hosts.omega.nixos =
    {
      config,
      lib,
      ...
    }:
    let
      # Fallback seguro: sem `suwayomi/admin_password` em `secrets/omega.yaml` a ativação
      # não quebra e o Traefik restringe a rota à malha `wt0` (ver `traefik.nix`).
      omegaSecretsRaw = builtins.readFile ../../../secrets/omega.yaml;
      hasBasicAuthSecret = builtins.match ".*(^|\n)suwayomi:[[:space:]].*" omegaSecretsRaw != null;
    in
    {
      sops.secrets = lib.optionalAttrs hasBasicAuthSecret {
        "suwayomi/admin_password" = {
          owner = "suwayomi";
          group = "suwayomi";
        };
      };

      # Leitor de mangá compatível com Mihon/Tachiyomi rodando como serviço nativo
      # (sem container): porta local consumida apenas pelo Traefik.
      services.suwayomi-server = {
        enable = true;
        settings.server = {
          ip = "127.0.0.1";
          port = 8093;
          downloadAsCbz = true;
          # Repositório mantido pela comunidade (Keiyoushi) com as extensões atualizadas.
          extensionRepos = [ "https://raw.githubusercontent.com/keiyoushi/extensions/repo/index.min.json" ];
          basicAuthEnabled = hasBasicAuthSecret;
          basicAuthUsername = lib.mkIf hasBasicAuthSecret "darkgui";
          basicAuthPasswordFile =
            lib.mkIf hasBasicAuthSecret
              config.sops.secrets."suwayomi/admin_password".path;
        };
      };
    };
}
