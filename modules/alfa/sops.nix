{ lib, ... }:
let
  secretsFile = ../../secrets/alfa.yaml;
in
{
  hosts.Alfa.nixos = {
    sops = {
      # Ativa automaticamente o arquivo padrão assim que `secrets/alfa.yaml` for criado com `sops secrets/alfa.yaml`
      defaultSopsFile = lib.mkIf (builtins.pathExists secretsFile) secretsFile;

      # Inclui tanto a chave do host quanto a chave do usuário `gui` (`&gui_alfa` no `.sops.yaml`)
      age.sshKeyPaths = [
        "/etc/ssh/ssh_host_ed25519_key"
        "/home/gui/.ssh/id_ed25519"
      ];
    };
  };
}
