{
  # Pacotes (sops, age, ssh-to-age) e `sops.age.sshKeyPaths` já vêm de `modules/nixos/common/nix.nix`.
  hosts.omega.nixos.sops.defaultSopsFile = ../../secrets/omega.yaml;
}
