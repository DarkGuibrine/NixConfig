{ lib, ... }:
let
  secretsFile = ../../secrets/alfa.yaml;
in
{
  hosts.Alfa.nixos =
    { config, ... }:
    let
      tackToken = config.sops.secrets."github/tack_token".path;
    in
    {
      sops = {
        # Ativa automaticamente o arquivo padrão quando `secrets/alfa.yaml` existe
        defaultSopsFile = lib.mkIf (builtins.pathExists secretsFile) secretsFile;

        # Usa exclusivamente a chave SSH do host (0600 root:root), sem depender de /home montado
        # nem exigir chave privada de usuário sem passphrase
        age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];

        # PAT do GitHub usado pelo `tack` para resolver pins de branch
        # (evita o rate limit de 60 req/h da API). 0400 para o gui somente.
        secrets."github/tack_token" = {
          owner = "gui";
          group = "users";
          mode = "0400";
        };
      };

      # Exporta o token apenas em shells interativos; sessões não interativas
      # (deploy-rs, scp, scripts) continuam sem GH_TOKEN no ambiente.
      programs.fish.interactiveShellInit = ''
        if test -r ${tackToken}
            set -gx GH_TOKEN (cat ${tackToken})
        end
      '';
    };
}
