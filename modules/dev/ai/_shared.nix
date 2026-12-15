let
  rulesDir = ./assets/shared/rules;
  ignoreTemplate = ./assets/shared/ignore/geminiignore;

  aiMemoryPort = 49374;
  aiMemoryUrl = "http://127.0.0.1:${toString aiMemoryPort}/mcp";
  aiMemoryBin = home: "${home}/.local/bin/ai-memory";
  context7Url = "https://mcp.context7.com/mcp";
in
{
  inherit
    rulesDir
    ignoreTemplate
    aiMemoryPort
    aiMemoryUrl
    aiMemoryBin
    context7Url
    ;

  mkToolGuard =
    pkgs:
    pkgs.writers.writePython3 "ai-tool-guard" {
      flakeIgnore = [ "E501" ];
    } (builtins.readFile ./assets/shared/tool-guard.py);
}
