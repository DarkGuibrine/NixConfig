{
  roles.dev.nixos =
    { pkgs, ... }:
    {
      # Com nix-direnv criando GC roots por projeto, mantemos apenas .drv leves para inspeção
      # sem reter outputs pesados de compilação globalmente em /nix/store.
      nix.settings = {
        keep-outputs = false;
        keep-derivations = true;
      };

      environment.systemPackages = with pkgs; [
        cisco-packet-tracer_9
        gcc
        gnumake
        mcp-nixos
        php
      ];
    };
}
