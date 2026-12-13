# Claude Code: MCPs do registro central, guards, hook do rtk, statusline,
# CLAUDE.md global e skills compartilhadas arquivadas fora de ~/.agents/skills.
{ inputs, ... }:
{
  flake.modules.homeManager.dev =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      llmAgentsPkgs = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
      home = config.home.homeDirectory;

      guard = pkgs.writers.writePython3 "claude-guard" {
        flakeIgnore = [ "E501" ];
      } (builtins.readFile ./assets/claude-guard.py);

      nixfmtOnEdit = pkgs.writeShellScript "claude-nixfmt" ''
        f=$(${lib.getExe pkgs.jq} -r '.tool_input.file_path // empty')
        case "$f" in
          *.nix) [ -f "$f" ] && ${lib.getExe pkgs.nixfmt} "$f" ;;
        esac
        exit 0
      '';

      notify = pkgs.writeShellScript "claude-notify" ''
        msg=$(${lib.getExe pkgs.jq} -r '.message // "Aguardando você"')
        ${lib.getExe' pkgs.libnotify "notify-send"} -a "Claude Code" "Claude Code" "$msg"
        exit 0
      '';

      sharedSkills = [
        "caveman"
        "commit"
        "executing-plans"
        "find-bugs"
        "gh-cli"
        "graphify"
        "handoff"
        "nix-packaging"
        "nixos-ecosystem"
        "nixos-managing"
        "obsidian-bases"
        "obsidian-cli"
        "obsidian-headless"
        "obsidian-markdown"
        "ponytail"
        "receiving-code-review"
        "security-audit"
        "systematic-debugging"
        "test-driven-development"
        "using-git-worktrees"
        "verification-before-completion"
        "writing-plans"
      ];
    in
    {
      programs.claude-code = {
        enable = true;
        package = llmAgentsPkgs.claude-code;
        mutableSettings = true;
        enableMcpIntegration = true;
        context = ./assets/claude-CLAUDE.md;

        mcpServers = {
          context-mode = config.programs.mcp.servers.context-mode // {
            args = [
              "${home}/.gemini/config/context-mode/server.mjs"
              "--agent"
              "claude-code"
            ];
          };
        };

        plugins =
          lib.genAttrs [
            "claude-md-management"
            "claude-code-setup"
            "code-review"
            "code-simplifier"
            "commit-commands"
            "hookify"
            "security-guidance"
            "session-report"
            "skill-creator"
          ] (name: "${inputs.claude-plugins-official}/plugins/${name}")
          // lib.genAttrs [
            "insecure-defaults"
            "sharp-edges"
            "differential-review"
            "git-cleanup"
          ] (name: "${inputs.trailofbits-skills}/plugins/${name}");

        agents.nix-reviewer = ''
          ---
          name: nix-reviewer
          description: Revisa diffs do flake /etc/nixos contra as regras de ai/AGENTS.md (dendritic, segredos, tack, cache de inputs). Use antes de commitar mudanças em módulos Nix.
          tools: Read, Grep, Glob, Bash
          model: sonnet
          ---

          Você revisa mudanças no flake NixOS em /etc/nixos. Não edite arquivos.

          1. Leia ai/AGENTS.md e o diff (`git diff` e `git diff --staged`).
          2. Aponte violações: `flake.nix` ou `.tack/default.nix` editados à mão,
             `imports = [ ./arquivo ]`, feature fora de `flake.modules.nixos.<nome>`/`flake.modules.homeManager.<nome>`, `specialArgs`,
             segredo em texto ou em `environment`, `follows` em inputs que não devem ter,
             comentários desnecessários.
          3. Aponte bugs prováveis de avaliação (atributo inexistente, tipo errado, opção
             renomeada). Confirme opções no MCP `nixos` quando houver dúvida.
          4. Responda com uma lista curta: arquivo:linha, problema, correção sugerida.
             Sem elogios, sem resumo do diff.
        '';

        settings = {
          spinnerTipsEnabled = false;
          cleanupPeriodDays = 60;

          env = {
            DISABLE_AUTOUPDATER = "1";
            DISABLE_TELEMETRY = "1";
            BASH_MAX_OUTPUT_LENGTH = "50000";
          };

          permissions = {
            allow = [
              "Bash(git status:*)"
              "Bash(git diff:*)"
              "Bash(git log:*)"
              "Bash(git show:*)"
              "Bash(git branch:*)"
              "Bash(nix eval:*)"
              "Bash(nix flake show:*)"
              "Bash(nix flake metadata:*)"
              "Bash(nix fmt:*)"
              "Bash(just check)"
              "Bash(just fmt)"
              "Bash(just diff)"
              "Bash(rtk bypass:*)"
            ];
            deny = [
              "Read(~/.ssh/**)"
              "Read(~/.gnupg/**)"
              "Read(~/.aws/**)"
              "Read(~/.netrc)"
              "Read(~/.config/gh/hosts.yml)"
              "Read(**/secrets/**)"
              "Edit(**/secrets/**)"
              "Read(**/*.pem)"
              "Read(**/auth.json)"
              "Bash(sudo:*)"
            ];
            ask = [ "Bash(rm -rf:*)" ];
          };

          hooks = {
            PostToolUse = [
              {
                matcher = "Edit|Write|MultiEdit";
                hooks = [
                  {
                    type = "command";
                    command = "${nixfmtOnEdit}";
                    timeout = 15;
                  }
                ];
              }
            ];

            Notification = [
              {
                hooks = [
                  {
                    type = "command";
                    command = "${notify}";
                    timeout = 5;
                  }
                ];
              }
            ];

            PreToolUse = [
              {
                matcher = "Bash|Read|Write|Edit|MultiEdit|NotebookEdit";
                hooks = [
                  {
                    type = "command";
                    command = "${guard}";
                    timeout = 5;
                  }
                ];
              }
              {
                matcher = "Bash";
                hooks = [
                  {
                    type = "command";
                    command = "${lib.getExe pkgs.rtk} hook claude";
                    timeout = 5;
                  }
                ];
              }
            ];
          };

          statusLine = {
            type = "command";
            command = "${lib.getExe' llmAgentsPkgs.ccusage "ccusage"} statusline";
            padding = 0;
          };
        };
      };

      home.file =
        lib.genAttrs' sharedSkills (
          name:
          lib.nameValuePair ".claude/skills/${name}" {
            source = config.lib.file.mkOutOfStoreSymlink "${home}/.local/share/antigravity/Nox-Workspace/dependencias/skills-archive/claude-shared/${name}";
          }
        )
        // {
          ".claude/skills/using-tmux-for-interactive-commands".source =
            "${inputs.superpowers-lab}/skills/using-tmux-for-interactive-commands";
        };
    };
}
