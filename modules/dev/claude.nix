# Claude Code: MCPs do registro central, guards, hook do rtk, statusline,
# CLAUDE.md global e skills compartilhadas de ~/.agents/skills.
{
  home.dev =
    {
      config,
      inputs,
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

      sharedSkills = [
        "caveman"
        "graphify"
        "nix-packaging"
        "nixos-ecosystem"
        "nixos-managing"
        "obsidian-bases"
        "obsidian-cli"
        "obsidian-headless"
        "obsidian-markdown"
        "ponytail"
        "systematic-debugging"
        "verification-before-completion"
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
          context7 = {
            type = "http";
            url = "https://mcp.context7.com/mcp";
          };
        };

        settings = {
          permissions = {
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

          hooks.PreToolUse = [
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

          statusLine = {
            type = "command";
            command = "${lib.getExe' llmAgentsPkgs.ccusage "ccusage"} statusline";
            padding = 0;
          };
        };
      };

      home.file = lib.genAttrs' sharedSkills (
        name:
        lib.nameValuePair ".claude/skills/${name}" {
          source = config.lib.file.mkOutOfStoreSymlink "${home}/.agents/skills/${name}";
        }
      );
    };
}
