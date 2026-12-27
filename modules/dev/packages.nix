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
        # tomli 2.5.0 já satisfaz semgrep 1.180 (upstream ainda fixa ~=2.4.0).
        (semgrep.overridePythonAttrs (old: {
          pythonRelaxDeps = (old.pythonRelaxDeps or [ ]) ++ [ "tomli" ];
        }))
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
