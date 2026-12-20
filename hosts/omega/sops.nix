{
  # Pacotes (sops, age, ssh-to-age) e `sops.age.sshKeyPaths` já vêm de `modules/system/nix.nix`.
  flake.modules.nixos.omega.sops = {
    defaultSopsFile = ../../secrets/omega.yaml;

    # Chave SSH do usuário nixos para o `nixos-git-sync` acessar o Forgejo local.
    # Provisionada via sops para sobreviver a reinstalações/recriação de /home.
    secrets."git/nixos_ed25519" = {
      owner = "nixos";
      group = "users";
      mode = "0400";
      path = "/home/nixos/.ssh/id_ed25519";
    };
  };
}
