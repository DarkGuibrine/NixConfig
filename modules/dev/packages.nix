# Pacotes de usuário da feature `home.dev`: toolchains, LSPs, formatadores e utilitários.
_: {
  flake.modules.homeManager.dev =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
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
        semgrep
        sqlite
        uv
        yq-go

        godot
        wordcraft
        #aseprite
        nixfmt
        prettier
        ruff
        gofumpt
      ];
    };
}
