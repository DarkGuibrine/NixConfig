# Registro central de servidores MCP (compartilhado entre Zed e OpenCode),
# `direnv` com integração `nix-direnv`/`angrr` e variáveis de sessão do SOPS.
{
  flake.modules.homeManager.dev =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      aiMemoryBin = "${config.home.homeDirectory}/.local/bin/ai-memory";
    in
    {
      home.sessionVariables = {
        # O `sops` 3.13 não casa a chave SSH via `SOPS_AGE_SSH_PRIVATE_KEY_FILE`;
        # converter a ed25519 do usuário (recipient `gui_alfa`) em identidade age sob demanda.
        SOPS_AGE_KEY_CMD = "ssh-to-age -private-key -i $HOME/.ssh/id_ed25519";
        # Editor dedicado do sops; `EDITOR`/`VISUAL` continuam `vim` para o resto do sistema.
        SOPS_EDITOR = "nano";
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
            context7 = {
              url = "https://mcp.context7.com/mcp";
            };
            gsd = {
              command = lib.getExe pkgs.nodejs;
              args = [ "${pkgs.gsd-core}/bin/gsd-mcp-server.js" ];
            };
          };
        };
      };
    };
}
