# Claude Code: skills e MCPs SSOT compartilhados, 5 subagents SOTA,
# guards unificados, hooks de formatação/notificação e statusline.
let
  shared = import ./_shared.nix;
in
{ inputs, ... }:
{
  flake.modules.homeManager.dev =
    {
      lib,
      pkgs,
      ...
    }:
    let
      llmAgentsPkgs = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
      toolGuard = shared.mkToolGuard pkgs;

      nixfmtOnEdit = pkgs.writeShellApplication {
        name = "claude-nixfmt";
        runtimeInputs = [
          pkgs.jq
          pkgs.nixfmt
        ];
        text = ''
          f=$(jq -r '.tool_input.file_path // empty')
          case "$f" in
            */.tack/default.nix|*hardware-configuration.nix) exit 0 ;;
            *.nix) [ -f "$f" ] && { nixfmt "$f" || true; } ;;
          esac
          exit 0
        '';
      };

      notify = pkgs.writeShellApplication {
        name = "claude-notify";
        runtimeInputs = [
          pkgs.jq
          pkgs.libnotify
        ];
        text = ''
          msg=$(jq -r '.message // "Aguardando você"')
          notify-send -a "Claude Code" "Claude Code" "$msg"
          exit 0
        '';
      };
    in
    {
      programs.claude-code = {
        enable = true;
        package = llmAgentsPkgs.claude-code;
        mutableSettings = true;
        enableMcpIntegration = true;
        context = ./assets/claude/CLAUDE.md;
        agentsDir = ./assets/claude/agents;

        plugins = lib.genAttrs [
          "claude-md-management"
          "claude-code-setup"
          "hookify"
          "session-report"
        ] (name: "${inputs.claude-plugins-official}/plugins/${name}");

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
            ];
            deny = [
              "Read(~/.ssh/**)"
              "Read(~/.gnupg/**)"
              "Read(~/.aws/**)"
              "Read(~/.netrc)"
              "Read(~/.config/gh/**)"
              "Read(~/.config/sops/age/**)"
              "Read(**/.git-credentials)"
              "Read(~/.docker/config.json)"
              "Read(~/.kube/config)"
              "Read(**/secrets/**)"
              "Edit(**/secrets/**)"
              "Read(**/*.pem)"
              "Edit(**/*.pem)"
              "Read(**/*.key)"
              "Edit(**/*.key)"
              "Read(**/auth.json)"
              "Edit(**/.git/**)"
              "Bash(sudo:*)"
              "Bash(doas:*)"
              "Bash(pkexec:*)"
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
                    command = lib.getExe nixfmtOnEdit;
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
                    command = lib.getExe notify;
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
                    command = "${toolGuard} --mode claude";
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
    };
}
