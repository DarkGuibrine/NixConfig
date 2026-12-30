# Registro SSOT dos servidores MCP; cada harness recebe o formato que espera.
let
  shared = import ./_shared.nix;
in
{
  pkgs,
  lib,
  home,
}:
let
  servers = {
    nixos.command = lib.getExe pkgs.mcp-nixos;
    ai-memory = {
      command = shared.aiMemoryBin home;
      args = [
        "mcp-bridge"
        "--no-session-id"
        "--server-url"
        shared.aiMemoryUrl
      ];
    };
    context7.url = shared.context7Url;
    netbird.url = shared.netbirdMcpUrl;
    playwright = {
      command = lib.getExe pkgs.playwright-mcp;
      args = [ "--headless" ];
    };
  };

  opencodeServers = lib.mapAttrs (
    _: server:
    if server ? url then
      {
        type = "remote";
        inherit (server) url;
      }
    else
      {
        type = "local";
        command = [ server.command ] ++ (server.args or [ ]);
        protocol = "legacy";
      }
  ) servers;
in
{
  inherit servers opencodeServers;
}
