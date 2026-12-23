# Configuração declarativa do Antigravity: módulo oficial para contexto/MCP,
# hooks do guard e ai-memory, agentes e regras; skills vêm de `skills.nix`.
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
      toolGuard = shared.mkToolGuard pkgs;
      aiMemoryHookCmd =
        event:
        "\"${shared.aiMemoryBin config.home.homeDirectory}\" --data-dir \"${config.home.homeDirectory}/.local/share/ai-memory\" hook --event ${event} --agent antigravity-cli --server-url http://127.0.0.1:${toString shared.aiMemoryPort} --project-strategy repo-root";
    in
    {
      programs.antigravity-cli = {
        enable = true;
        package = null;
        mutableSettings = true;
        enableMcpIntegration = true;
        context.AGENTS = ./assets/antigravity/AGENTS.md;
      };

      home = {
        file = {
          ".gemini/.geminiignore.template" = {
            force = true;
            source = shared.ignoreTemplate;
          };
          ".gemini/config/agents".source = ./assets/antigravity/agents;
          ".gemini/config/rules".source = shared.rulesDir;
          ".gemini/config/hooks.json" = {
            force = true;
            text = builtins.toJSON {
              safety-guard.PreToolUse = [
                {
                  matcher = "run_command|read_file|write_file|edit_file";
                  hooks = [
                    {
                      type = "command";
                      command = "${toolGuard} --mode antigravity";
                      timeout = 5;
                    }
                  ];
                }
              ];
              ai-memory = {
                PreToolUse = [
                  {
                    matcher = "";
                    hooks = [
                      {
                        type = "command";
                        command = aiMemoryHookCmd "pre-tool-use";
                      }
                    ];
                  }
                ];
                PostToolUse = [
                  {
                    matcher = "";
                    hooks = [
                      {
                        type = "command";
                        command = aiMemoryHookCmd "post-tool-use";
                      }
                    ];
                  }
                ];
                SessionStart = [
                  {
                    matcher = "";
                    hooks = [
                      {
                        type = "command";
                        command = aiMemoryHookCmd "session-start";
                      }
                    ];
                  }
                ];
                PreInvocation = [
                  {
                    matcher = "";
                    hooks = [
                      {
                        type = "command";
                        command = aiMemoryHookCmd "pre-invocation";
                      }
                    ];
                  }
                ];
                Stop = [
                  {
                    matcher = "";
                    hooks = [
                      {
                        type = "command";
                        command = aiMemoryHookCmd "stop";
                      }
                    ];
                  }
                ];
              };
            };
          };
        };

        activation.antigravitySetup = lib.hm.dag.entryBefore [ "checkLinkTargets" ] ''
          for rel in ".gemini/AGENTS.md" ".gemini/config/agents" ".gemini/config/rules"; do
            target="$HOME/$rel"
            if [ -e "$target" ] && [ ! -L "$target" ]; then
              run rm -rf "$target"
            fi
          done
        '';

        activation.antigravityMcpAllow = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          cfg="$HOME/.gemini/config/config.json"
          if [ -f "$cfg" ]; then
            tmp="$(mktemp)"
            ${lib.getExe pkgs.jq} '
              .userSettings.globalPermissionGrants.allow =
                (((.userSettings.globalPermissionGrants.allow // []) + ["mcp(context7/*)", "mcp(nixos/*)"]) | unique)
            ' "$cfg" > "$tmp" && mv "$tmp" "$cfg"
          fi
        '';
      };
    };
}
