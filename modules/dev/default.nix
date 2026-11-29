_: {
  nixos.dev =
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
  home.dev =
    { inputs, lib, ... }:
    {
      imports = [ inputs.nox-extension-developer.homeModules.default ];

      home.file = {
        ".gemini/AGENTS.md" = {
          force = true;
          text = builtins.readFile ./assets/antigravity-AGENTS.md;
        };

        # O pacote Nix do graphify não expõe o interpretador com o módulo
        # `graphify` no sys.path. Este wrapper permite `python -c "import graphify"`,
        # que a skill usa nas etapas 2+.
        ".local/bin/graphify-python" = {
          executable = true;
          text = ''
            #!/bin/sh
            set -eu
            bin=$(command -v graphify || true)
            [ -n "$bin" ] || { echo "graphify nao encontrado no PATH" >&2; exit 1; }
            dir=$(dirname "$(realpath "$bin")")
            site=$(echo "$dir/../lib"/python*/site-packages)
            py=$(head -n1 "$dir/.graphify-wrapped" | sed 's/^#! *//')
            PYTHONPATH="$site''${PYTHONPATH:+:$PYTHONPATH}" exec "$py" "$@"
          '';
        };
      };

      # `stylix.targets.opencode` gera `themes/stylix.json`, mas ainda seta
      # `programs.opencode.tui` (OpenCode 1, ignorado pelo OpenCode 2).
      # Usamos `cli.theme` + `mutableSettings` para aplicar o tema no OpenCode 2
      # sem sobrescrever o `cli.json` mutável do app.
      programs.opencode = {
        enable = true;
        enableMcpIntegration = true;
        mutableSettings = true;
        tui = lib.mkForce { };
        cli.theme = {
          name = "stylix";
          mode = "system";
        };
        validateFiles.cli = true;
      };
    };
}
