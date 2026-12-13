# Pacotes de usuário para agentes de IA, IDEs agenticas, conhecimento e grafos.
{ inputs, ... }:
{
  flake.modules.homeManager.dev =
    { pkgs, ... }:
    let
      inherit (pkgs.stdenv.hostPlatform) system;
      antigravityPkgs = inputs.antigravity-nix.packages.${system};
      llmAgentsPkgs = inputs.llm-agents.packages.${system};
    in
    {
      home.packages = with pkgs; [
        llmAgentsPkgs.claude-desktop
        # Telemetria de custo, review de diff, skills, rastreio de código por IA
        # e busca de docs já otimizada para LLM.
        llmAgentsPkgs.ccusage
        llmAgentsPkgs.hunk
        llmAgentsPkgs.skills
        llmAgentsPkgs.git-ai
        llmAgentsPkgs.context-hub
        antigravity-acp
        antigravityPkgs.default # Google Antigravity 2.0 Base App
        antigravityPkgs.google-antigravity-cli # Google Antigravity CLI (agy)
        antigravityPkgs.google-antigravity-ide # Google Antigravity IDE
        lmstudio
        opencode-desktop

        defuddle
        graphify
        obsidian
        obsidian-headless
      ];
    };
}
