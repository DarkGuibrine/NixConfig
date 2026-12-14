# Configuração declarativa do OpenCode 2: skills SOTA compartilhadas,
# política em `AGENTS.md`, 5 subagents dedicados e MCPs V2 definidos em `mcp.nix`.
let
  shared = import ./_shared.nix;
in
{
  flake.modules.homeManager.dev =
    { lib, ... }:
    let
      skillNames = shared.skillNames lib;
    in
    {
      home.activation.opencodeCleanSlate = lib.hm.dag.entryBefore [ "checkLinkTargets" ] ''
        for f in ".config/opencode/AGENTS.md" ".config/opencode/agents/test-verifier.md" ".config/opencode/agents/bug-triager.md" ".config/opencode/agents/code-reviewer.md" ".config/opencode/agents/security-reviewer.md" ".config/opencode/agents/nix-reviewer.md"; do
          target="$HOME/$f"
          if [ -e "$target" ] && [ ! -L "$target" ]; then
            run rm -f "$target"
          fi
        done

        for d in ${lib.concatStringsSep " " skillNames}; do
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
        skills = shared.skillsAttrset lib;

        agents = {
          test-verifier = ./assets/opencode/agents/test-verifier.md;
          bug-triager = ./assets/opencode/agents/bug-triager.md;
          code-reviewer = ./assets/opencode/agents/code-reviewer.md;
          security-reviewer = ./assets/opencode/agents/security-reviewer.md;
          nix-reviewer = ./assets/opencode/agents/nix-reviewer.md;
        };

        commands = {
          check = ''
            ---
            description: Pipeline de CI do flake (fmt, lint, flake check, dry-build)
            ---
            Rode `nix run .#check` no repositório e reporte o resultado por etapa.
            Em caso de falha, cole o erro exato e o arquivo:linha; não resuma o log.
          '';
          review = ''
            ---
            description: Revisão adversarial do diff atual (code-reviewer)
            agent: code-reviewer
            subagent: true
            ---
            Revise as mudanças atuais $ARGUMENTS. Inspecione `git diff`, `git diff --staged` e os callers dos símbolos alterados; reporte apenas achados com path:line e um veredicto curto.
          '';
          security = ''
            ---
            description: Auditoria de segurança do escopo atual (security-reviewer)
            agent: security-reviewer
            subagent: true
            ---
            Audite a segurança de $ARGUMENTS (por padrão, o diff atual). Mapeie entradas não confiáveis, autenticação/autorização, segredos e injeção; reporte só caminhos verificáveis com severidade e correção mínima.
          '';
          debug = ''
            ---
            description: Isola causa-raiz de erro/log (bug-triager)
            agent: bug-triager
            subagent: true
            ---
            Investigue o erro ou log a seguir em modo somente-leitura: $ARGUMENTS. Devolva reprodução mínima, cadeia de chamadas decisiva e causa-raiz com arquivo:linha.
          '';
          verify = ''
            ---
            description: Executa build/teste/check em contexto isolado (test-verifier)
            agent: test-verifier
            subagent: true
            ---
            Execute as verificações pedidas: $ARGUMENTS. Se nenhum comando vier, rode o check padrão do repositório e reporte PASS/FAIL com comandos, contagem e erro decisivo.
          '';
          "nix-review" = ''
            ---
            description: Revisão de diff Nix contra ai/AGENTS.md (nix-reviewer)
            agent: nix-reviewer
            subagent: true
            ---
            Revise o diff atual em /etc/nixos $ARGUMENTS contra `ai/AGENTS.md`: dendricidade, segredos, tack, cache de inputs e opções NixOS/Home Manager. Liste só problemas com path:line e correção sugerida.
          '';
        };
      };
    };
}
