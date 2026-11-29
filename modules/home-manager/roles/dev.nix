{
  roles.dev.home =
    {
      config,
      inputs,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (pkgs.stdenv.hostPlatform) system;
      antigravityPkgs = inputs.antigravity-nix.packages.${system};
      aiMemoryBin = "${config.home.homeDirectory}/.local/bin/ai-memory";
      gitBin = lib.getExe pkgs.git;
    in
    {
      imports = [ inputs.nox-extension-developer.homeModules.default ];

      home = {
        sessionVariables = {
          # O `sops` 3.13 não casa a chave SSH via `SOPS_AGE_SSH_PRIVATE_KEY_FILE`;
          # converter a ed25519 do usuário (recipient `gui_alfa`) em identidade age sob demanda.
          SOPS_AGE_KEY_CMD = "ssh-to-age -private-key -i $HOME/.ssh/id_ed25519";
          # Editor dedicado do sops; `EDITOR`/`VISUAL` continuam `vim` para o resto do sistema.
          SOPS_EDITOR = "nano";
        };

        packages = with pkgs; [
          # --- Linguagens, Toolchains & LSPs ---
          ast-grep
          bun
          difftastic
          duckdb
          git-lfs
          gitleaks
          nil
          nixd
          nodejs
          pmbootstrap
          python3
          rtk
          semgrep
          sqlite
          uv
          yq-go

          # --- IDEs, Agentes IA & Engines ---
          antigravity-acp
          antigravityPkgs.default # Google Antigravity 2.0 Base App
          antigravityPkgs.google-antigravity-cli # Google Antigravity CLI (agy)
          antigravityPkgs.google-antigravity-ide # Google Antigravity IDE
          godot
          lmstudio
          opencode-desktop
          wordcraft
          #aseprite
          nixfmt
          prettier
          ruff
          gofumpt

          # --- Conhecimento, Docs & Grafos ---
          defuddle
          graphify
          obsidian
          obsidian-headless
        ];

        file = {
          ".gemini/AGENTS.md" = {
            force = true;
            text = ''
              # PROJECT NOX — POLÍTICA GLOBAL DE ORGANIZAÇÃO (ANTIGRAVITY)

              Política global e persistente válida para todas as sessões, modelos, agentes principais e subagentes do Google Antigravity neste sistema (**NixOS**).

              1. **Workspace exclusivo do Antigravity**: `~/.local/share/antigravity/Nox-Workspace/`.
                 - Ferramentas reutilizáveis específicas → `ferramentas/`
                 - Downloads auxiliares → `downloads/`
                 - Testes, benchmarks, fixtures e clones descartáveis → `laboratorios/`
                 - Scripts próprios → `scripts/` · Hooks locais → `hooks/`
                 - Documentação técnica → `documentacao/`
                 - Relatórios e auditorias → `relatorios/`
                 - Inventários → `inventarios/`
                 - Dependências e arquivos de skills → `dependencias/` (ex.: `skills-archive/`)
                 - Temporários próprios → `temporarios/` (ou `mktemp`)
                 - Backups pontuais de config e bundles → `backups/`
              2. **Proibido poluir `~/`**: não criar arquivos ou pastas técnicas soltas na raiz da Home (`~/`) por conveniência.
              3. **Projetos reais**: código, testes e dependências de repositórios reais permanecem no respectivo repositório. Nunca usar o `Nox-Workspace` como depósito de código de usuário.
              4. **Respeitar NixOS e diretórios nativos**:
                 - Este host roda **NixOS**. Pacotes declarativos, serviços base (`ai-memory`, `llama-cpp`) e `programs.mcp.servers` (Zed/OpenCode) pertencem a `/etc/nixos/`.
                 - Consulte o MCP `nixos` (`mcp-nixos`) para opções NixOS/Home Manager e o `Context7` para documentação atualizada de libs/frameworks.
                 - `~/.gemini/config/` (`mcp_config.json`, `hooks.json`, `plugins/`) é gerido automaticamente pelo Antigravity; respeitar `~/.gemini/`, `~/.config/`, `~/.local/bin/`, XDG, caches e credenciais.
                 - Nunca expor tokens, chaves ou segredos em logs ou relatórios.
              5. **Memória persistente (`ai-memory`)**:
                 - O sistema de memória ativo é o `akitaonrails/ai-memory` (`http://127.0.0.1:49374`, dados em `~/.local/share/ai-memory/`), rodando como serviço systemd do usuário e conectado ao `llama-cpp` local (`127.0.0.1:8080/v1`, `qwen3.5-9b`), com backup diário da wiki em `Nox-Workspace/backups/ai-memory-wiki.bundle`.
                 - Use as skills `ai-memory-*` para recuperação, handoffs e páginas duráveis; não duplique vaults ou bancos.
              6. **Skills, Context Budget e Eficiência**:
                 - Mantenha o catálogo global enxuto (< ~170 skills) para não estourar o contexto do prompt. Arquive packs ociosos em `Nox-Workspace/dependencias/skills-archive/` e vincule skills específicas de stack (ex.: `godot-*`) apenas no `.gemini/skills/` e `.agents/skills/` do projeto alvo (ignoradas via `.git/info/exclude`).
                 - `context-mode` (MCP de economia/busca de contexto), `ponytail` (simplicidade/YAGNI), `caveman` (concisão) e `rtk` (otimização de CLI) atuam de forma complementar. Nunca suprima erros, evidências de testes ou achados de segurança.
              7. **Segurança e alterações destrutivas**:
                 - Nunca executar `rm -rf` amplo, `chmod -R` indiscriminado ou alterações destrutivas sem inventário prévio e confirmação.
            '';
          };

          # O pacote Nix do graphify não expõe o interpretador com o módulo
          # `graphify` no sys.path. Este wrapper permite `python -c "import graphify"`,
          # que a skill usa nas etapas 2+.
          ".local/bin/graphify-python" = {
            executable = true;
            text = ''
              #!/bin/sh
              set -eu
              bin=$(command -v graphify || true)
              [ -n "$bin" ] || { echo "graphify nao encontrado no PATH" >&2; exit 1; }
              dir=$(dirname "$(realpath "$bin")")
              site=$(echo "$dir/../lib"/python*/site-packages)
              py=$(head -n1 "$dir/.graphify-wrapped" | sed 's/^#! *//')
              PYTHONPATH="$site''${PYTHONPATH:+:$PYTHONPATH}" exec "$py" "$@"
            '';
          };
        };
      };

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

      programs = {
        direnv = {
          enable = true;
          nix-direnv.enable = true;
          # Atualiza o mtime dos GC roots em `.direnv/` ao entrar no projeto para integração com `services.angrr`
          stdlib = ''
            if command -v angrr >/dev/null 2>&1; then
              source "${pkgs.angrr}/share/direnv/lib/angrr.sh"
              _angrr_auto_use "$@"
            fi
          '';
        };

        # Registro central de servidores MCP compartilhado entre Zed e OpenCode
        mcp = {
          enable = true;
          servers = {
            nixos = {
              command = lib.getExe pkgs.mcp-nixos;
            };
            context-mode = {
              command = lib.getExe pkgs.nodejs;
              args = [
                "${config.home.homeDirectory}/.gemini/config/context-mode/server.mjs"
                "--agent"
                "opencode"
              ];
            };
            ai-memory = {
              command = aiMemoryBin;
              args = [
                "mcp-bridge"
                "--no-session-id"
                "--server-url"
                "http://127.0.0.1:49374/mcp"
              ];
            };
          };
        };

        zed-editor = {
          enable = true;
          enableMcpIntegration = true;
          userSettings = {
            language_models.openai_compatible.llama-cpp-local = {
              api_url = "http://127.0.0.1:8080/v1";
              available_models = [
                {
                  name = "qwen3.5:9b";
                  display_name = "Qwen3.5 9B (Local Vulkan)";
                  max_tokens = 32768;
                }
                {
                  name = "qwen3:14b";
                  display_name = "Qwen3 14B (Local Vulkan)";
                  max_tokens = 16384;
                }
                {
                  name = "qwen3:8b";
                  display_name = "Qwen3 8B (Local Vulkan)";
                  max_tokens = 32768;
                }
                {
                  name = "qwen3-coder:30b-a3b";
                  display_name = "Qwen3 Coder 30B-A3B MoE (Híbrido VRAM+RAM)";
                  max_tokens = 32768;
                }
                {
                  name = "qwen2.5-coder:14b";
                  display_name = "Qwen2.5 Coder 14B (Local Vulkan)";
                  max_tokens = 32768;
                }
                {
                  name = "qwen2.5-coder:7b";
                  display_name = "Qwen2.5 Coder 7B (Local Vulkan)";
                  max_tokens = 32768;
                }
                {
                  name = "qwen2.5-coder:3b";
                  display_name = "Qwen2.5 Coder 3B (Local Vulkan)";
                  max_tokens = 32768;
                }
                {
                  name = "deepseek-r1:8b";
                  display_name = "DeepSeek R1 0528 8B (Raciocínio)";
                  max_tokens = 32768;
                }
                {
                  name = "gemma4:12b";
                  display_name = "Gemma 4 12B (Multimodal/PT-BR)";
                  max_tokens = 16384;
                }
                {
                  name = "gemma4:e4b";
                  display_name = "Gemma 4 E4B (Multimodal Rápido)";
                  max_tokens = 32768;
                }
                {
                  name = "qwen3.5:4b";
                  display_name = "Qwen3.5 4B (Ultra-Rápido)";
                  max_tokens = 32768;
                }
              ];
            };
          };
        };

        # `stylix.targets.opencode` gera `themes/stylix.json`, mas ainda seta
        # `programs.opencode.tui` (OpenCode 1, ignorado pelo OpenCode 2).
        # Usamos `cli.theme` + `mutableSettings` para aplicar o tema no OpenCode 2
        # sem sobrescrever o `cli.json` mutável do app.
        opencode = {
          enable = true;
          enableMcpIntegration = true;
          mutableSettings = true;
          tui = lib.mkForce { };
          cli.theme = {
            name = "stylix";
            mode = "system";
          };
          validateFiles.cli = true;
        };

        nox-extension-developer = {
          enable = true;
          installCli = true;
          targets = {
            opencode = true;
            # Mantém ~/.gemini/config/ fora do Home Manager (AGENTS.md) e disponibiliza
            # a skill atualizada em skills-archive para symlink por projeto de extensão.
            extraPaths = [
              ".local/share/antigravity/Nox-Workspace/dependencias/skills-archive/nox-extension-developer"
            ];
          };
        };
      };
    };
}
