{
  hosts.Alfa.nixos = {
    # Cache binário Nix (Harmonia) para x86_64-linux exposto apenas na malha NetBird (wt0)
    services.harmonia.cache = {
      enable = true;
      settings.bind = "0.0.0.0:5000";
      # Para assinar os NARs automaticamente, gere uma chave com:
      #   nix-store --generate-binary-cache-key cache.alfa.internal /tmp/cache.sec /tmp/cache.pub
      # e armazene a chave privada via sops-nix em `signKeyPaths`.
    };

    networking.firewall.interfaces.wt0.allowedTCPPorts = [ 5000 ];
  };
}
