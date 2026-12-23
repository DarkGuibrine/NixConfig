# Configuração declarativa do OpenCode 2: settings em JSON versionado,
# política em `AGENTS.md`, 7 subagents e MCPs V2 derivados de `_mcp.nix`.
let
  models = import ./_models.nix;
  mcp = import ./_mcp.nix;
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
      opencodeSettings = builtins.fromJSON (builtins.readFile ./assets/opencode/settings.json);
      mcpServers = mcp {
        inherit pkgs lib;
        home = config.home.homeDirectory;
      };
      localModels = lib.listToAttrs (
        map (
          m:
          lib.nameValuePair m.id {
            modelID = m.preset.alias;
            name = m.displayName;
            capabilities = {
              tools = true;
              input = [ "text" ];
              output = [ "text" ];
            };
            limit = {
              context = if m.preset ? ctx-size then lib.toInt m.preset.ctx-size else models.defaultCtxSize;
              output = 8192;
            };
          }
        ) (builtins.filter (m: m.displayName != null) models.catalog)
      );
    in
    {
      home = {
        activation.opencodeCleanSlate = lib.hm.dag.entryBefore [ "checkLinkTargets" ] ''
          for f in ".config/opencode/AGENTS.md" ".config/opencode/agents/test-verifier.md" ".config/opencode/agents/bug-triager.md" ".config/opencode/agents/code-reviewer.md" ".config/opencode/agents/security-reviewer.md" ".config/opencode/agents/nix-reviewer.md" ".config/opencode/agents/infra-ops-auditor.md" ".config/opencode/agents/ui-qa-auditor.md" ".config/opencode/oh-my-opencode-slim.json" ".config/opencode/opencode.jsonc" ".config/opencode/dcp.jsonc"; do
            target="$HOME/$f"
            if [ -e "$target" ] && [ ! -L "$target" ]; then
              run rm -f "$target"
            fi
          done
        '';

        file = {
          ".config/opencode/oh-my-opencode-slim.json".source = pkgs.writeText "oh-my-opencode-slim.json" (
            builtins.toJSON (builtins.fromJSON (builtins.readFile ./assets/opencode/oh-my-opencode-slim.json))
          );
          ".config/opencode/dcp.jsonc".source = ./assets/opencode/dcp.jsonc;
        };
      };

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
          attention = {
            notifications = true;
            sound = true;
            volume = 0.4;
          };
          diffs = {
            source = "branch";
            wrap = "word";
            tree = true;
            view = "auto";
          };
          session = {
            tps = true;
            sidebar = "auto";
            markdown = "rendered";
          };
          tabs = {
            mode = "auto";
            scope = "cwd";
            layout = "horizontal";
          };
          debug.turn_tokens = "verbose";
        };
        validateFiles = {
          cli = true;
          config = true;
        };

        settings = opencodeSettings // {
          mcp = {
            timeout = {
              startup = 30000;
              catalog = 45000;
            };
            servers = mcpServers.opencodeServers;
          };
          providers = (opencodeSettings.providers or { }) // {
            llamacpp = {
              name = "llama.cpp local";
              package = "@opencode/ai/providers/openai-compatible";
              settings = {
                baseURL = models.apiBaseUrl;
                apiKey = "llama-cpp-local";
              };
              models = localModels;
            };
          };
        };

        context = ./assets/opencode/AGENTS.md;

        agents = {
          test-verifier = ./assets/opencode/agents/test-verifier.md;
          bug-triager = ./assets/opencode/agents/bug-triager.md;
          code-reviewer = ./assets/opencode/agents/code-reviewer.md;
          security-reviewer = ./assets/opencode/agents/security-reviewer.md;
          nix-reviewer = ./assets/opencode/agents/nix-reviewer.md;
          infra-ops-auditor = ./assets/opencode/agents/infra-ops-auditor.md;
          ui-qa-auditor = ./assets/opencode/agents/ui-qa-auditor.md;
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
            Audite a segurança de $ARGUMENTS (por padrão, o diff atual), mantendo o escopo pequeno (poucos arquivos; se amplo, divida). Mapeie entradas não confiáveis, autenticação/autorização, segredos e injeção; reporte só caminhos verificáveis com severidade e correção mínima.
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
          plan = ''
            ---
            description: Planeja uma mudança antes de implementar
            ---
            Elabore um plano técnico atômico e verificável para: $ARGUMENTS. Use a skill `writing-plans`; não edite arquivos ainda. Liste arquivos, passos, validação e riscos.
          '';
          commit = ''
            ---
            description: Cria commit atômico convencional após validar
            ---
            Revise `git status -sb` e `git diff` (staged/unstaged), rode `nix run .#check` se ainda não passou nesta rodada e crie um commit atômico no padrão `<tipo>(<escopo>): <imperativo>` conforme `ai/AGENTS.md`. Contexto: $ARGUMENTS. Não use `--no-verify`.
          '';
          pr = ''
            ---
            description: Prepara PR com gh e pede confirmação
            ---
            Prepare um PR para as mudanças atuais $ARGUMENTS: rode `just check`, resuma o diff em PT-BR, proponha título e descrição conforme o repo e pergunte antes de criar o PR com `gh`. Não faça push de branch default.
          '';
          "pins-update" = ''
            ---
            description: Audita e atualiza pins do tack com validação
            ---
            Para os pins $ARGUMENTS (ou todos se vazio): rode primeiro `nix run .#tack -- look`, liste o drift e peça confirmação antes de rodar `nix run .#tack -- update ...`; depois valide com `nix run .#check`. Nunca edite `flake.nix` ou `.tack` à mão.
          '';
          skill = ''
            ---
            description: Carrega qualquer skill pelo ID e aplica no pedido
            ---
            Carregue a skill `$1` com o tool `skill` e aplique-a ao pedido a seguir: $2
          '';
          caveman = ''
            ---
            description: Comprime AGENTS.md/CLAUDE.md/docs com caveman-compress
            ---
            Carregue a skill `caveman-compress` e aplique-a em: $ARGUMENTS
          '';
          "infra-audit" = ''
            ---
            description: Auditoria de containers, rede e CI (infra-ops-auditor)
            agent: infra-ops-auditor
            subagent: true
            ---
            Audite infraestrutura/containers/CI em: $ARGUMENTS. Verifique tags fixas, exposição de rede, segredos e workflows; reporte severidade, path:line e correção mínima.
          '';
          "ui-qa" = ''
            ---
            description: Auditoria de UI/acessibilidade (ui-qa-auditor)
            agent: ui-qa-auditor
            subagent: true
            ---
            Audite UI/UX e acessibilidade WCAG 2.2 AA de: $ARGUMENTS. Reporte problemas com path:line e correção mínima.
          '';
        };
      };
    };
}
