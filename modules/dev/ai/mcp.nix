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
    };
}
