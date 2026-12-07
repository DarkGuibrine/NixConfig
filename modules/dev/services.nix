# Serviços e timers systemd do usuário: `ai-memory` (MCP server local) e o
# backup diário em Git bundle da wiki.
{
  flake.modules.homeManager.dev =
    {
      config,
      pkgs,
      ...
    }:
    let
      aiMemoryBin = "${config.home.homeDirectory}/.local/bin/ai-memory";
      gitBin = pkgs.lib.getExe pkgs.git;
    in
    {
      systemd.user = {
        services = {
          ai-memory = {
            Unit = {
              Description = "ai-memory MCP server (user service)";
              Documentation = [ "https://github.com/akitaonrails/ai-memory" ];
            };
            Service = {
              Type = "simple";
              EnvironmentFile = "-${config.home.homeDirectory}/.config/ai-memory/env";
              ExecStart = "${aiMemoryBin} --data-dir ${config.home.homeDirectory}/.local/share/ai-memory --config ${config.home.homeDirectory}/.local/share/ai-memory/config.toml serve --transport http --enable-web";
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
              ExecStart = "${pkgs.writeShellScript "ai-memory-wiki-backup" ''
                set -euo pipefail
                wiki="${config.home.homeDirectory}/.local/share/ai-memory/wiki"
                dest="${config.home.homeDirectory}/.local/share/antigravity/Nox-Workspace/backups"
                if [ -d "$wiki/.git" ]; then
                  mkdir -p "$dest"
                  ${gitBin} -C "$wiki" bundle create "$dest/ai-memory-wiki.bundle.tmp" --all
                  mv "$dest/ai-memory-wiki.bundle.tmp" "$dest/ai-memory-wiki.bundle"
                fi
              ''}";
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
