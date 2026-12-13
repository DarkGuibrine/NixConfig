# Serviços de memória e grafo para agentes: `ai-memory` (serviço systemd do
# usuário), backup diário em Git bundle e wrapper Python para o Graphify.
let
  shared = import ./_shared.nix;
in
{
  flake.modules.homeManager.dev =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      home = config.home.homeDirectory;
      wikiBackup = pkgs.writeShellApplication {
        name = "ai-memory-wiki-backup";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.git
        ];
        text = ''
          wiki="${home}/.local/share/ai-memory/wiki"
          dest="${home}/.local/share/antigravity/Nox-Workspace/backups"
          if [ -d "$wiki/.git" ]; then
            mkdir -p "$dest"
            git -C "$wiki" bundle create "$dest/ai-memory-wiki.bundle.tmp" --all
            mv "$dest/ai-memory-wiki.bundle.tmp" "$dest/ai-memory-wiki.bundle"
          fi
        '';
      };
    in
    {
      # O pacote Nix do graphify não expõe o interpretador com o módulo
      # `graphify` no sys.path. Este wrapper permite `python -c "import graphify"`,
      # usado na etapa 2+ da indexação estrutural.
      home.file.".local/bin/graphify-python" = {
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

      systemd.user = {
        services = {
          ai-memory = {
            Unit = {
              Description = "ai-memory MCP server (user service)";
              Documentation = [ "https://github.com/akitaonrails/ai-memory" ];
              After = [ "network.target" ];
              StartLimitIntervalSec = "5min";
              StartLimitBurst = 5;
            };
            Service = {
              Type = "simple";
              EnvironmentFile = "-${home}/.config/ai-memory/env";
              ExecStart = "${shared.aiMemoryBin home} --data-dir ${home}/.local/share/ai-memory --config ${home}/.local/share/ai-memory/config.toml serve --transport http --enable-web";
              Restart = "on-failure";
              RestartSec = "5s";
              NoNewPrivileges = true;
              PrivateTmp = true;
            };
            Install = {
              WantedBy = [ "default.target" ];
            };
          };

          ai-memory-wiki-backup = {
            Unit = {
              Description = "Backup Git bundle da wiki do ai-memory";
            };
            Service = {
              Type = "oneshot";
              ExecStart = lib.getExe wikiBackup;
            };
          };
        };

        timers.ai-memory-wiki-backup = {
          Unit = {
            Description = "Timer diário de backup da wiki do ai-memory";
          };
          Timer = {
            OnCalendar = "daily";
            Persistent = true;
          };
          Install = {
            WantedBy = [ "timers.target" ];
          };
        };
      };
    };
}
