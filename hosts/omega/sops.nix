{
  # Pacotes (sops, age, ssh-to-age) e `sops.age.sshKeyPaths` já vêm de `modules/system/nix.nix`.
  flake.modules.nixos.omega.sops.defaultSopsFile = ../../secrets/omega.yaml;
}
