# Cache binário Nix (Harmonia) exposto apenas na malha NetBird (wt0).
# Desligado nos dois hosts enquanto não houver chave de assinatura no sops.
{ lib, ... }:
{
  nixos.harmonia = _: {
    services.harmonia = {
      cache = {
        enable = false;
        settings.bind = "0.0.0.0:5000";
        # Para assinar os NARs automaticamente:
        #   nix-store --generate-binary-cache-key cache.<host>.internal \
        #     /var/lib/secrets/harmonia.sec /var/lib/secrets/harmonia.pub
        # O ideal é mover a chave para `sops-nix` e referenciar
        # `config.sops.secrets.harmonia.path` (ver P0 em brain/04).
        signKeyPaths = lib.optional (builtins.pathExists "/var/lib/secrets/harmonia.sec") "/var/lib/secrets/harmonia.sec";
      };

      gc.enable = false;
    };
  };
}
