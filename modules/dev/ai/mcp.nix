# Registro central de servidores MCP compartilhado entre Zed, OpenCode e Claude Code.
let
  shared = import ./_shared.nix;
in
{
  flake.modules.nixos.dev =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.mcp-nixos ];
    };

  flake.modules.homeManager.dev =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      programs.mcp = {
        enable = true;
        servers = {
          nixos.command = lib.getExe pkgs.mcp-nixos;
          ai-memory = {
            command = shared.aiMemoryBin config.home.homeDirectory;
            args = [
              "mcp-bridge"
              "--no-session-id"
              "--server-url"
              shared.aiMemoryUrl
            ];
          };
          context7.url = shared.context7Url;
        };
      };

      # OpenCode 2 usa `mcp.servers` (V2). O `programs.mcp` continua sendo o
      # registro compartilhado para Zed/Claude; o OpenCode recebe os servidores
      # em formato nativo, com `protocol = "legacy"` nos servidores locais
      # (mcp-nixos/ai-memory ainda não falam a revisão MCP 2026-07-28).
      programs.opencode.settings.mcp.servers = {
        nixos = {
          type = "local";
          command = [ (lib.getExe pkgs.mcp-nixos) ];
          protocol = "legacy";
        };
        ai-memory = {
          type = "local";
          command = [
            (shared.aiMemoryBin config.home.homeDirectory)
            "mcp-bridge"
            "--no-session-id"
            "--server-url"
            shared.aiMemoryUrl
          ];
          protocol = "legacy";
        };
        context7 = {
          type = "remote";
          url = shared.context7Url;
        };
      };
    };
}
