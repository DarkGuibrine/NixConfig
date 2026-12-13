# Configuração declarativa do OpenCode 2: skills SOTA compartilhadas de `assets/ai/`,
# política em `AGENTS.md`, subagents dedicados e 3 MCPs essenciais.
{
  flake.modules.homeManager.dev =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      sharedSkillsDir = ./assets/ai/skills;
      sharedSkillNames = builtins.attrNames (
        lib.filterAttrs (_: type: type == "directory") (builtins.readDir sharedSkillsDir)
      );
      aiMemoryBin = "${config.home.homeDirectory}/.local/bin/ai-memory";
    in
    {
      home.activation.opencodeCleanSlate = lib.hm.dag.entryBefore [ "checkLinkTargets" ] ''
        for f in ".config/opencode/AGENTS.md" ".config/opencode/agents/test-verifier.md" ".config/opencode/agents/code-reviewer.md" ".config/opencode/agents/security-reviewer.md" ".config/opencode/agents/nix-reviewer.md"; do
          target="$HOME/$f"
          if [ -e "$target" ] && [ ! -L "$target" ]; then
            run rm -f "$target"
          fi
        done

        for d in ${lib.concatStringsSep " " sharedSkillNames}; do
          target="$HOME/.config/opencode/skills/$d"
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
        enableMcpIntegration = false;
        mutableSettings = true;
        tui = lib.mkForce { };
        cli = {
          theme = {
            name = "stylix";
            mode = "system";
          };
          attention.notifications = true;
        };
        validateFiles = {
          cli = true;
          config = true;
        };

        context = ./assets/opencode/AGENTS.md;
        skills = lib.genAttrs sharedSkillNames (name: sharedSkillsDir + "/${name}");

        agents = {
          test-verifier = ./assets/opencode/agents/test-verifier.md;
          code-reviewer = ./assets/opencode/agents/code-reviewer.md;
          security-reviewer = ./assets/opencode/agents/security-reviewer.md;
          nix-reviewer = ./assets/opencode/agents/nix-reviewer.md;
        };

        commands.check = ''
          ---
          description: Pipeline de CI do flake (fmt, lint, flake check, dry-build)
          ---
          Rode `nix run .#check` no repositório e reporte o resultado por etapa.
          Em caso de falha, cole o erro exato e o arquivo:linha; não resuma o log.
        '';

        settings.mcp = {
          ai-memory = {
            type = "local";
            command = [
              aiMemoryBin
              "mcp-bridge"
              "--no-session-id"
              "--server-url"
              "http://127.0.0.1:49374/mcp"
            ];
          };
          context7 = {
            type = "remote";
            url = "https://mcp.context7.com/mcp";
          };
          nixos = {
            type = "local";
            command = [ (lib.getExe pkgs.mcp-nixos) ];
          };
        };
      };
    };
}
