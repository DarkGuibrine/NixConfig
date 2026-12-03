# Pacotes de usuário da feature `home.dev`: toolchains/LSPs, IDEs e agentes IA,
# além das ferramentas de conhecimento e grafos.
{
  home.dev =
    { inputs, pkgs, ... }:
    let
      inherit (pkgs.stdenv.hostPlatform) system;
      antigravityPkgs = inputs.antigravity-nix.packages.${system};
      # Claude Code vem do flake dedicado (release nativo atualizado de hora em
      # hora) em vez do nixpkgs, que atrasa semanas.
      claudeCodePkg = inputs.claude-code.packages.${system}.default;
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
        claudeCodePkg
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
