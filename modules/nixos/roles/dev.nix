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

      # Poda automática de GC roots temporários (`.direnv/` e symlinks `result*`) sem uso há 14 dias
      services.angrr = {
        enable = true;
        period = "14d";
        timer.enable = true;
      };

      # Garante que o `angrr` remova symlinks órfãos antes da coleta de lixo agendada do `nh`
      systemd.services.angrr = {
        wantedBy = [ "nh-clean.service" ];
        before = [ "nh-clean.service" ];
      };

      environment.systemPackages = with pkgs; [
        #cisco-packet-tracer_9
        gcc
        gnumake
        mcp-nixos
        nixpkgs-review
        php
        nixfmt
        prettier
        ruff
        gofumpt
      ];
    };
}
