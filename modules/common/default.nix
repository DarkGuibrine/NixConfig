# Base compartilhada Alfa + omega.
# Regra: o que é igual nos 2 hosts vive aqui; delta específico fica no host.
{
  imports = [
    ./nix.nix
    ./shell.nix
    ./security.nix
    ./services.nix
    ./base.nix
  ];
}
