# Configuração declarativa do Antigravity (regras, skills, agents, catálogo e hook);
# `config.json`, `mcp_config.json` e `plugins/` seguem mutáveis para o app.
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

      agyUseSkill = pkgs.writeShellApplication {
        name = "agy-use-skill";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.findutils
          pkgs.jq
        ];
        text = ''
          CATALOG_DIR="$HOME/.gemini/catalog/skills"
          AGENT_DIR="$HOME/.gemini/catalog/agents"
          IGNORE_TPL="$HOME/.gemini/.geminiignore.template"

          if [ "''${1:-}" = "--list" ] || [ $# -eq 0 ]; then
            echo "Available catalog skills ($CATALOG_DIR):"
            find -L "$CATALOG_DIR" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort
            if [ -d "$AGENT_DIR" ]; then
              echo ""
              echo "Available catalog agents ($AGENT_DIR):"
              find -L "$AGENT_DIR" -mindepth 1 -maxdepth 1 -name '*.md' -printf '%f\n' | sort | while IFS= read -r f; do
                printf '%s\n' "''${f%.md}"
              done
            fi
            echo ""
            echo "Usage: agy-use-skill <skill1> [skill2...] | agy-use-skill --agent <agent1> [agent2...]"
            exit 0
          fi

          if [ "''${1:-}" = "--agent" ]; then
            shift
            [ $# -gt 0 ] || { echo "Error: specify at least one agent name" >&2; exit 1; }
            mkdir -p .agents/agents
            for agent in "$@"; do
              src="$AGENT_DIR/$agent.md"
              [ -f "$src" ] || { echo "Error: agent '$agent' not found in $AGENT_DIR" >&2; exit 1; }
              cp -f "$src" ".agents/agents/$agent.md"
              echo "Installed .agents/agents/$agent.md"
            done
            exit 0
          fi

          for skill in "$@"; do
            if [ ! -f "$CATALOG_DIR/$skill/SKILL.md" ]; then
              echo "Error: skill '$skill' not found in $CATALOG_DIR" >&2
              exit 1
            fi
          done

          mkdir -p .agents
          SKILLS_JSON=".agents/skills.json"
          if [ ! -f "$SKILLS_JSON" ]; then
            printf '%s\n' '{"entries":[{"path":"~/.gemini/catalog/skills","include_only":[]}]}' | jq . > "$SKILLS_JSON"
          fi

          NEW_ARGS=$(printf '%s\n' "$@" | jq -R . | jq -s .)
          TMP=$(mktemp)
          jq --argjson add "$NEW_ARGS" '
            .entries = (
              (.entries // [])
              | map(
                  if .path == "~/.gemini/catalog/skills" then
                    .include_only = (((.include_only // []) + $add) | unique)
                  else . end
                )
            )
          ' "$SKILLS_JSON" > "$TMP" && mv "$TMP" "$SKILLS_JSON"

          if [ ! -f ".geminiignore" ] && [ -f "$IGNORE_TPL" ]; then
            cp "$IGNORE_TPL" ".geminiignore"
            echo "Created .geminiignore from template."
          fi

          echo "Updated $SKILLS_JSON:"
          jq . "$SKILLS_JSON"
        '';
      };

      mcpSeedFile = pkgs.writeText "antigravity-mcp-seed.json" (
        builtins.toJSON {
          mcpServers = {
            ai-memory = {
              command = shared.aiMemoryBin config.home.homeDirectory;
              args = [
                "mcp-bridge"
                "--no-session-id"
                "--server-url"
                shared.aiMemoryUrl
              ];
            };
            context7.url = shared.context7Url;
            nixos = {
              command = lib.getExe pkgs.mcp-nixos;
              args = [ ];
            };
          };
        }
      );
    in
    {
      home = {
        packages = [ agyUseSkill ];

        file = {
          ".gemini/AGENTS.md" = {
            force = true;
            text = builtins.readFile ./assets/antigravity/AGENTS.md;
          };
          ".gemini/.geminiignore.template" = {
            force = true;
            source = shared.ignoreTemplate;
          };
          ".gemini/config/agents".source = ./assets/antigravity/agents;
          ".gemini/config/rules".source = shared.rulesDir;
          ".gemini/config/skills".source = shared.skillsDir;
          ".gemini/catalog/agents".source = shared.catalogDir + "/agents";
          ".gemini/catalog/skills".source = shared.catalogDir + "/skills";
          ".gemini/catalog/workspace-template".source = shared.catalogDir + "/workspace-template";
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
          for rel in ".gemini/config/agents" ".gemini/config/rules" ".gemini/config/skills" ".gemini/catalog/agents" ".gemini/catalog/skills" ".gemini/catalog/workspace-template" ".gemini/catalog/scripts"; do
            target="$HOME/$rel"
            if [ -d "$target" ] && [ ! -L "$target" ]; then
              run rm -rf "$target"
            fi
          done

          mcpCfg="$HOME/.gemini/config/mcp_config.json"
          if [ ! -e "$mcpCfg" ]; then
            run mkdir -p "$HOME/.gemini/config"
            run install -m 0600 "${mcpSeedFile}" "$mcpCfg"
          fi
        '';
      };
    };
}
