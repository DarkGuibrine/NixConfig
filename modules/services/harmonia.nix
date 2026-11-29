# Cache binário Nix (Harmonia) exposto apenas na malha NetBird (wt0).
# Desligado nos dois hosts enquanto não houver chave de assinatura no sops.
_: {
  nixos.harmonia = _: {
    services.harmonia = {
      cache = {
        enable = false;
        settings.bind = "0.0.0.0:5000";
        # Antes de reativar `cache.enable`, cadastrar a chave em `sops-nix`
        # e apontar `signKeyPaths = [ config.sops.secrets.<chave>.path ];`.
        signKeyPaths = [ ];
      };

      gc.enable = false;
    };
  };
}
