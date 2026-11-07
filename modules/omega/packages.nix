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
        ncdu
        ripgrep
        fd

        # --- Ferramentas de Desenvolvimento & Rede ---
        nixd
        dig
        opencode
        rclone
      ];
    };
}
