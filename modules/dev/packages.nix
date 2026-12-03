# Pacotes de usuário da feature `home.dev`: toolchains/LSPs, IDEs e agentes IA,
# além das ferramentas de conhecimento e grafos.
{
  home.dev =
    { inputs, pkgs, ... }:
    let
      inherit (pkgs.stdenv.hostPlatform) system;
      antigravityPkgs = inputs.antigravity-nix.packages.${system};
      # Claude Code (CLI nativo) e o app desktop oficial vêm do llm-agents.nix,
      # atualizado diariamente; o nixpkgs atrasa semanas. A GUI roda em FHS
      # porque baixa o CLI em runtime na primeira sessão.
      llmAgentsPkgs = inputs.llm-agents.packages.${system};
    in
    {
      home.packages = with pkgs; [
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
        llmAgentsPkgs.claude-code
        llmAgentsPkgs.claude-desktop
        # Telemetria de custo, review de diff, skills, rastreio de código por IA
        # e compressão de saída MCP.
        llmAgentsPkgs.ccusage
        llmAgentsPkgs.hunk
        llmAgentsPkgs.skills
        llmAgentsPkgs.git-ai
        llmAgentsPkgs.mcptoon
        # Busca de docs/skills já otimizadas para LLM (evita webfetch cru).
        llmAgentsPkgs.context-hub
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
    };
}
