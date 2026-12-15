# Registro central de servidores MCP compartilhado entre Zed, Claude Code e Antigravity;
# o OpenCode consome o mesmo SSOT em `opencode.nix`.
let
  mcp = import ./_mcp.nix;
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
    let
      servers = mcp {
        inherit pkgs lib;
        home = config.home.homeDirectory;
      };
    in
    {
      programs.mcp = {
        enable = true;
        inherit (servers) servers;
      };
    };
}
