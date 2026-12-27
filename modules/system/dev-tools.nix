# Tooling de desenvolvimento Nix no perfil do sistema. Fora do SO base de
# propósito: a VPS não precisa dele; o devShell tem a versão mais nova.
{ inputs, ... }:
{
  flake.modules.nixos.dev-tools =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        deploy-rs
        dix
        inputs.iets.packages.${pkgs.stdenv.hostPlatform.system}.default
        just
        lixPackageSets.git.nix-eval-jobs
        lixPackageSets.git.nix-fast-build
        nix-output-monitor
        nix-tree
        nvd
      ];
    };
}
