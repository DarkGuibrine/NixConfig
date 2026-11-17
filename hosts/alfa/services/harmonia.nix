{
  hosts.Alfa.nixos =
    { lib, ... }:
    {
      # Cache binário Nix (Harmonia) para x86_64-linux exposto apenas na malha NetBird (wt0)
      # Desativado temporariamente para economizar RAM
      services.harmonia = {
        cache = {
          enable = false;
          settings.bind = "0.0.0.0:5000";
          # Para assinar os NARs automaticamente, gere uma chave com:
          #   nix-store --generate-binary-cache-key cache.alfa.internal /var/lib/secrets/harmonia.sec /var/lib/secrets/harmonia.pub
          # ou armazene a chave privada via sops-nix e registre a pública em `modules/nixos/common/caches.nix`.
          signKeyPaths = lib.optional (builtins.pathExists "/var/lib/secrets/harmonia.sec") "/var/lib/secrets/harmonia.sec";
        };

        gc.enable = false;
      };

      # networking.firewall.interfaces.wt0.allowedTCPPorts = [ 5000 ];
    };
}
