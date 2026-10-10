{ ... }:
{
  hosts.omega.nixos =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        # --- Terminal e Utilitários de Sistema ---
        screen
        btop
        fastfetch
        unzip
        unrar
        just
        openssl
        jq

        # --- Ferramentas de Desenvolvimento ---
        nixd
        dig
        opencode
      ];
    };
}
