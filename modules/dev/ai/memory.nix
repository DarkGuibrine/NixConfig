# Serviços de memória para agentes: `ai-memory` (serviço systemd do usuário)
# e backup diário em Git bundle.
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
