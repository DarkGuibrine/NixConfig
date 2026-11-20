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
      aiMemoryBin = "${inputs.ai-memory.packages.${system}.default}/bin/ai-memory";
      pythonBin = lib.getExe pkgs.python3;
      rtkBin = lib.getExe pkgs.rtk;
      hooksDir = "${config.home.homeDirectory}/.local/share/antigravity/Nox-Workspace/hooks";
      mkAiMemoryHook = event: [
        {
          matcher = "";
          hooks = [
            {
              type = "command";
              command = "${aiMemoryBin} --data-dir ${config.home.homeDirectory}/.local/share/ai-memory hook --event ${event} --agent antigravity-cli --server-url http://127.0.0.1:49374";
            }
          ];
        }
      ];
    in
    {
      home = {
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
          inputs.ai-memory.packages.${system}.default
          antigravity-acp
          antigravityPkgs.default # Google Antigravity 2.0 Base App
          antigravityPkgs.google-antigravity-cli # Google Antigravity CLI (agy)
          antigravityPkgs.google-antigravity-ide # Google Antigravity IDE
          godot
          lmstudio
          opencode-desktop
          wordcraft
          aseprite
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
                 - Scripts próprios → `scripts/`
                 - Documentação técnica → `documentacao/`
                 - Relatórios e auditorias → `relatorios/`
                 - Inventários → `inventarios/`
                 - Temporários próprios → `temporarios/` (ou `mktemp`)
                 - Backups pontuais de config → `backups/`
              2. **Proibido poluir `~/`**: não criar arquivos ou pastas técnicas soltas na raiz da Home (`~/`) por conveniência.
              3. **Projetos reais**: código, testes e dependências de repositórios reais permanecem no respectivo repositório. Nunca usar o `Nox-Workspace` como depósito de código de usuário.
              4. **Respeitar NixOS e diretórios nativos**:
                 - Este host roda **NixOS** (não Arch Linux/`pacman`). Pacotes declarativos do sistema/usuário pertencem a `/etc/nixos/` (flake + Home Manager).
                 - Respeitar `~/.gemini/`, `~/.config/`, `~/.local/bin/`, XDG, caches e credenciais.
                 - Nunca expor tokens, chaves ou segredos em logs ou relatórios.
              5. **Memória persistente (`ai-memory`)**:
                 - O sistema de memória ativo é o `akitaonrails/ai-memory` (`http://127.0.0.1:49374`, dados em `~/.local/share/ai-memory/`), integrado via MCP e hooks tanto no Antigravity quanto no OpenCode.
                 - Use as skills `ai-memory-*` para recuperação, handoffs e páginas duráveis; não duplique vaults ou bancos.
              6. **Convivência das ferramentas de eficiência**:
                 - `context-mode` (MCP de economia/busca de contexto), `ponytail` (simplicidade/YAGNI), `caveman` (concisão) e `rtk` (otimização de CLI) atuam de forma complementar. Nunca suprima erros, evidências de testes ou achados de segurança.
              7. **Segurança e alterações destrutivas**:
                 - Nunca executar `rm -rf` amplo, `chmod -R` indiscriminado ou alterações destrutivas sem inventário prévio e confirmação.
            '';
          };

          ".local/share/antigravity/Nox-Workspace/hooks/safety_net.py" = {
            executable = true;
            force = true;
            text = ''
              #!/usr/bin/env python3
              """PreToolUse safety-net hook for Antigravity (run_command)."""
              import json
              import re
              import sys

              DENY_PATTERNS = [
                  (r"(?:^|[;&|]\s*)rm\s+-[^\n]*r[^\n]*\s+(/|~|\$HOME|${config.home.homeDirectory}/?)(?:\s|$|[;&|])", "Bloqueado: remoção recursiva em raiz ou $HOME."),
                  (r"rm\s+-[^\n]*r[^\n]*\s+[^\n]*(\.config/opencode|\.local/share/opencode|\.local/share/ai-memory|nox-workspace/memoria|OpenCode-Memory)", "Bloqueado: proteção ativa contra remoção do OpenCode, ai-memory ou Vault."),
                  (r"\bgit\s+push\b[^\n]*(?:\s--force(?:\s|$|[;&|])|\s-f(?:\s|$|[;&|]))", "Bloqueado: git push --force sem --force-with-lease."),
                  (r"\bgit\s+reset\s+--hard\b", "Bloqueado: git reset --hard pode descartar alterações não salvas."),
                  (r"\bgit\s+clean\s+-[^\n]*f", "Bloqueado: git clean -f remove arquivos não rastreados irreversivelmente."),
                  (r"\b(mkfs\.[a-z0-9]+|dd\s+if=[^\n]*of=/dev/)", "Bloqueado: operação destrutiva de disco/dispositivo."),
                  (r":\(\)\s*\{\s*:\s*\|\s*:\s*&\s*\}\s*;\s*:", "Bloqueado: fork bomb detectado."),
              ]

              ASK_PATTERNS = [
                  (r"(\.gemini/config/|chmod\s+-R\s+777)", "Confirmação obrigatória: alteração em configuração global do Antigravity ou permissão ampla."),
              ]


              def main() -> None:
                  try:
                      payload = json.load(sys.stdin)
                  except Exception as exc:
                      print(json.dumps({"decision": "ask", "reason": f"safety-net: JSON inválido no hook ({exc})."}))
                      return

                  tool_call = payload.get("toolCall", {})
                  if tool_call.get("name") != "run_command":
                      print(json.dumps({"decision": "ask"}))
                      return

                  cmd = tool_call.get("args", {}).get("CommandLine", "")
                  for pattern, reason in DENY_PATTERNS:
                      if re.search(pattern, cmd):
                          print(json.dumps({"decision": "deny", "reason": reason}, ensure_ascii=False))
                          return

                  for pattern, reason in ASK_PATTERNS:
                      if re.search(pattern, cmd):
                          print(json.dumps({"decision": "force_ask", "reason": reason}, ensure_ascii=False))
                          return

                  print(json.dumps({"decision": "ask"}))


              if __name__ == "__main__":
                  main()
            '';
          };

          ".local/share/antigravity/Nox-Workspace/hooks/envsitter_guard.py" = {
            executable = true;
            force = true;
            text = ''
              #!/usr/bin/env python3
              """PreToolUse envsitter-guard hook for Antigravity (protects .env, secrets, keys)."""
              import json
              import re
              import sys

              SECRET_PATH_RE = re.compile(
                  r"(^|/)\.env(\.(?!example$|sample$|template$)[^/]+)?$"
                  r"|/\.config/opencode/secrets(/|$)"
                  r"|/(id_rsa|id_ed25519|credentials\.json|auth\.json)$"
                  r"|\.(pem|key|p12|pfx)$",
                  re.IGNORECASE,
              )

              CMD_SECRET_RE = re.compile(
                  r"(^|[;&|\s])(cat|head|tail|less|more|bat|grep|rg|sed|awk|cp|mv|scp|curl)\b[^\n]*"
                  r"(\.env(\.(?!example|sample|template)\S+)?\b|\.config/opencode/secrets/|id_rsa|id_ed25519|\.(pem|key)\b)"
                  r"|(?:^|[;&|\s])(printenv|env\s*$|export\s+-p)\b",
                  re.IGNORECASE,
              )


              def main() -> None:
                  try:
                      payload = json.load(sys.stdin)
                  except Exception as exc:
                      print(json.dumps({"decision": "ask", "reason": f"envsitter-guard: JSON inválido no hook ({exc})."}))
                      return

                  tool_call = payload.get("toolCall", {})
                  name = tool_call.get("name", "")
                  args = tool_call.get("args", {})

                  if name in ("read_file", "write_file", "edit_file"):
                      path = args.get("Path", "")
                      if SECRET_PATH_RE.search(path):
                          print(json.dumps({
                              "decision": "deny",
                              "reason": f"envsitter-guard: acesso bloqueado a arquivo sensível ({path}).",
                          }, ensure_ascii=False))
                          return
                      if name == "read_file":
                          print(json.dumps({"decision": "allow"}))
                          return

                  if name == "run_command":
                      cmd = args.get("CommandLine", "")
                      if CMD_SECRET_RE.search(cmd):
                          print(json.dumps({
                              "decision": "deny",
                              "reason": "envsitter-guard: comando bloqueado por possível leitura/exposição de .env, secrets ou chaves.",
                          }, ensure_ascii=False))
                          return

                  print(json.dumps({"decision": "ask"}))


              if __name__ == "__main__":
                  main()
            '';
          };

          ".gemini/config/mcp_config.json" = {
            force = true;
            text = builtins.toJSON {
              mcpServers = {
                nixos = {
                  command = lib.getExe pkgs.mcp-nixos;
                };
                context-mode = {
                  command = lib.getExe pkgs.nodejs;
                  args = [
                    "${config.home.homeDirectory}/.gemini/config/context-mode/server.mjs"
                    "--agent"
                    "gemini"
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
                  timeout = 5000;
                };
              };
            };
          };

          ".gemini/config/hooks.json" = {
            force = true;
            text = builtins.toJSON {
              ai-memory = {
                PreToolUse = mkAiMemoryHook "pre-tool-use";
                PostToolUse = mkAiMemoryHook "post-tool-use";
                SessionStart = mkAiMemoryHook "session-start";
                PreInvocation = mkAiMemoryHook "pre-invocation";
                Stop = mkAiMemoryHook "stop";
              };
              safety-net = {
                PreToolUse = [
                  {
                    matcher = "run_command";
                    hooks = [
                      {
                        type = "command";
                        command = "${pythonBin} ${hooksDir}/safety_net.py";
                        timeout = 5;
                      }
                    ];
                  }
                ];
              };
              envsitter-guard = {
                PreToolUse = [
                  {
                    matcher = "read_file|write_file|edit_file|run_command";
                    hooks = [
                      {
                        type = "command";
                        command = "${pythonBin} ${hooksDir}/envsitter_guard.py";
                        timeout = 5;
                      }
                    ];
                  }
                ];
              };
            };
          };

          ".gemini/config/plugins/rtk/hooks.json" = {
            force = true;
            text = builtins.toJSON {
              rtk-rewrite = {
                enabled = true;
                PreToolUse = [
                  {
                    matcher = "run_command";
                    hooks = [
                      {
                        type = "command";
                        command = "${rtkBin} hook antigravity";
                        timeout = 10;
                      }
                    ];
                  }
                ];
              };
            };
          };
        };
      };

      systemd.user.services.ai-memory = {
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
      };
    };
}
