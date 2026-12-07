# Tooling de desenvolvimento Nix no perfil do sistema. Fora do SO base de
# propósito: a VPS não precisa dele; o devShell tem a versão mais nova.
_: {
  flake.modules.nixos.dev-tools =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        deploy-rs
        dix
        just
        lixPackageSets.latest.nix-eval-jobs
        lixPackageSets.latest.nix-fast-build
        nix-output-monitor
        nix-tree
        nvd
      ];
    };
}
