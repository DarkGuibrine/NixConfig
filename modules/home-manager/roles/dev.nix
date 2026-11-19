{
  roles.dev.home =
    {
      inputs,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (pkgs.stdenv.hostPlatform) system;
      antigravityPkgs = inputs.antigravity-nix.packages.${system};
    in
    {
      home.packages = with pkgs; [
        # --- Linguagens, Toolchains & LSPs ---
        bun
        nil
        nixd
        nodejs
        pmbootstrap
        python3
        uv

        # --- IDEs, Agentes IA & Engines ---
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
