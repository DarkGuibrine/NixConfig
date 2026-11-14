{
  hosts.omega.nixos = {
    # Cache binário Nix (Harmonia) exposto apenas na malha privada NetBird (wt0)
    services.harmonia.cache = {
      enable = true;
      settings.bind = "0.0.0.0:5000";
      # Para assinar os NARs automaticamente, gere uma chave com:
      #   nix-store --generate-binary-cache-key cache.omega.internal /tmp/cache.sec /tmp/cache.pub
      # e armazene a chave privada via sops-nix em `signKeyPaths`.
    };

    networking.firewall.interfaces.wt0.allowedTCPPorts = [ 5000 ];
  };
}
