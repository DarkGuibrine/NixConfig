{ lib, ... }:
let
  secretsFile = ../../secrets/alfa.yaml;
in
{
  hosts.Alfa.nixos.sops = {
    # Ativa automaticamente o arquivo padrão quando `secrets/alfa.yaml` existe
    defaultSopsFile = lib.mkIf (builtins.pathExists secretsFile) secretsFile;

    # Usa exclusivamente a chave SSH do host (0600 root:root), sem depender de /home montado
    # nem exigir chave privada de usuário sem passphrase
    age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
  };
}
