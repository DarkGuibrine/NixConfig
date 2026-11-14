{
  hosts.omega.nixos =
    { lib, ... }:
    {
      # Cache binário Nix (Harmonia) exposto apenas na malha privada NetBird (wt0)
      services.harmonia = {
        cache = {
          enable = true;
          settings.bind = "0.0.0.0:5000";
          # Para assinar os NARs automaticamente, gere uma chave com:
          #   nix-store --generate-binary-cache-key cache.omega.internal /var/lib/secrets/harmonia.sec /var/lib/secrets/harmonia.pub
          # ou armazene a chave privada via sops-nix e registre a pública em `modules/common/caches.nix`.
          signKeyPaths = lib.optional (builtins.pathExists "/var/lib/secrets/harmonia.sec") "/var/lib/secrets/harmonia.sec";
        };

        gc.enable = true;
      };

      networking.firewall.interfaces.wt0.allowedTCPPorts = [ 5000 ];
    };
}
