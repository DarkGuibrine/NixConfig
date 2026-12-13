# Configuração declarativa do Antigravity (regras, skills, agents, catálogo e hook);
# `config.json`, `mcp_config.json` e `plugins/` seguem mutáveis para o app.
{
  flake.modules.homeManager.dev =
    { lib, pkgs, ... }:
    let
      preToolGuard = pkgs.writeShellApplication {
        name = "antigravity-pre-tool-guard";
        runtimeInputs = [
          pkgs.jq
          pkgs.gnugrep
        ];
        text = ''
          INPUT=$(cat || true)
          [ -n "$INPUT" ] || { printf '{"decision":"allow"}\n'; exit 0; }

          TOOL=$(printf '%s' "$INPUT" | jq -r '.toolCall.name // ""' 2>/dev/null || echo "")
          CMD=$(printf '%s' "$INPUT" | jq -r '.toolCall.args.CommandLine // ""' 2>/dev/null || echo "")
          PATH_ARG=$(printf '%s' "$INPUT" | jq -r '.toolCall.args.Path // ""' 2>/dev/null || echo "")

          deny() {
            jq -nc --arg reason "$1" '{"decision":"deny","reason":$reason}'
            exit 0
          }

          if [ "$TOOL" = "run_command" ] && [ -n "$CMD" ]; then
            if printf '%s' "$CMD" | grep -qE '(^|[;&|[:space:]])rm[[:space:]]+-[a-zA-Z]*[rR][a-zA-Z]*f[a-zA-Z]*[[:space:]]+(/(\*|[[:space:]]*$)|~(/|\*|[[:space:]]*$)|[$]HOME(/|\*|[[:space:]]*$))'; then
              deny "Blocked by safety guard: destructive rm -rf on root or home directory."
            fi
            if printf '%s' "$CMD" | grep -qE '(^|[;&|[:space:]])git[[:space:]]+push[[:space:]]+.*(--force|-f)([[:space:]]|$).*([[:space:]](main|master)([[:space:]]|$)|^[^#]*origin[[:space:]]+(main|master))'; then
              deny "Blocked by safety guard: force push to main/master."
            fi
            if printf '%s' "$CMD" | grep -qE '(^|[;&|[:space:]])sops[[:space:]]+(-d|--decrypt)([[:space:]]|$)'; then
              deny "Blocked by safety guard: sops decryption is forbidden."
            fi
            if printf '%s' "$CMD" | grep -qE '(\.ssh/id_|jetski-standalone-oauth-token)'; then
              deny "Blocked by safety guard: access to SSH private keys or Antigravity OAuth token."
            fi
          fi

          if [ "$TOOL" = "read_file" ] && [ -n "$PATH_ARG" ]; then
            if printf '%s' "$PATH_ARG" | grep -qE '(\.ssh/id_|jetski-standalone-oauth-token|/secrets/[^/]+\.yaml$)'; then
              deny "Blocked by safety guard: reading private keys, OAuth tokens, or sops secret files."
            fi
          fi

          printf '{"decision":"allow"}\n'
        '';
      };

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
            context7.url = "https://mcp.context7.com/mcp";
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
            text = builtins.readFile ./assets/antigravity-AGENTS.md;
          };
          ".gemini/.geminiignore.template" = {
            force = true;
            source = ./assets/antigravity/geminiignore;
          };
          ".gemini/config/agents".source = ./assets/antigravity/agents;
          ".gemini/config/rules".source = ./assets/antigravity/rules;
          ".gemini/config/skills".source = ./assets/antigravity/skills;
          ".gemini/catalog/agents".source = ./assets/antigravity/catalog/agents;
          ".gemini/catalog/skills".source = ./assets/antigravity/catalog/skills;
          ".gemini/catalog/workspace-template".source = ./assets/antigravity/catalog/workspace-template;
          ".gemini/config/hooks.json" = {
            force = true;
            text = builtins.toJSON {
              safety-guard.PreToolUse = [
                {
                  matcher = "run_command|read_file";
                  hooks = [
                    {
                      type = "command";
                      command = lib.getExe preToolGuard;
                      timeout = 5;
                    }
                  ];
                }
              ];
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
