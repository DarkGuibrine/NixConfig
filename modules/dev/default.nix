{ inputs, ... }:
{
  flake.modules.nixos.dev =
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
        gcc
        gnumake
        mcp-nixos
        nixpkgs-review
        php
      ];
    };
  flake.modules.homeManager.dev =
    { lib, pkgs, ... }:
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

        # GSD vem do pacote pinado em `pkgs/gsd-core.nix`; o instalador npm
        # reescrevia estes arquivos a cada atualização, fora do lock.
        ".config/opencode/plugins/gsd-core.js" = {
          force = true;
          source = "${pkgs.gsd-core}/.opencode/plugins/gsd-core.js";
        };
        ".config/opencode/plugins/gsd-statusline/tui.tsx" = {
          force = true;
          source = "${pkgs.gsd-core}/.opencode/plugins/gsd-statusline/tui.tsx";
        };
        # Mesmo pacote, diretórios inteiros: o instalador deixava cópias soltas
        # (8 MB) que ficavam para trás quando o pin do GSD subia.
        ".config/opencode/hooks".source = "${pkgs.gsd-core}/hooks";
        ".config/opencode/gsd-core".source = "${pkgs.gsd-core}/gsd-core";
        # Skills de segurança do Trail of Bits anunciadas apenas no OpenCode
        # (evita poluir ~/.agents/skills/ que o Antigravity varre globalmente).
        ".config/opencode/skills/sharp-edges".source =
          "${inputs.trailofbits-skills}/plugins/sharp-edges/skills/sharp-edges";
        ".config/opencode/skills/differential-review".source =
          "${inputs.trailofbits-skills}/plugins/differential-review/skills/differential-review";
        ".config/opencode/skills/variant-analysis".source =
          "${inputs.trailofbits-skills}/plugins/variant-analysis/skills/variant-analysis";
        ".config/opencode/skills/semgrep-rule-creator".source =
          "${inputs.trailofbits-skills}/plugins/semgrep-rule-creator/skills/semgrep-rule-creator";
        ".config/opencode/skills/supply-chain-risk-auditor".source =
          "${inputs.trailofbits-skills}/plugins/supply-chain-risk-auditor/skills/supply-chain-risk-auditor";
      };

      # Diretórios reais colidem com o symlink do Home Manager (`ln -Tsf` falha
      # em diretório); remove a cópia antiga antes do linkGeneration.
      home.activation.gsdDedupe = lib.hm.dag.entryBefore [ "checkLinkTargets" ] ''
        for d in hooks gsd-core; do
          target="$HOME/.config/opencode/$d"
          if [ -d "$target" ] && [ ! -L "$target" ]; then
            run rm -rf "$target"
          fi
        done
      '';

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
        validateFiles.config = true;
        cli.attention.notifications = true;

        commands.check = ''
          ---
          description: Pipeline de CI do flake (fmt, lint, flake check, dry-build)
          ---
          Rode `nix run .#check` no repositório e reporte o resultado por etapa.
          Em caso de falha, cole o erro exato e o arquivo:linha; não resuma o log.
        '';

        agents.nix-reviewer = ''
          ---
          description: Revisa diffs do flake /etc/nixos contra as regras de ai/AGENTS.md (dendritic, segredos, tack, cache de inputs).
          mode: subagent
          ---

          Você revisa mudanças no flake NixOS em /etc/nixos. Não edite arquivos.

          1. Leia ai/AGENTS.md e o diff (`git diff` e `git diff --staged`).
          2. Aponte violações: `flake.nix` ou `.tack/default.nix` editados à mão,
             `imports = [ ./arquivo ]`, feature fora de `flake.modules.nixos.<nome>`/`flake.modules.homeManager.<nome>`,
             `specialArgs`, segredo em texto ou em `environment`, `follows` em inputs que não devem ter,
             comentários desnecessários.
          3. Aponte bugs prováveis de avaliação (atributo inexistente, tipo errado, opção renomeada).
          4. Responda com uma lista curta: arquivo:linha, problema, correção sugerida. Sem resumo do diff.
        '';
      };
    };
}
