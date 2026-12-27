# Base da feature `dev`: políticas Nix/angrr para build local, toolchains no sistema,
# `direnv` com integração `nix-direnv`/`angrr` e variáveis de sessão do SOPS.
_: {
  flake.modules.nixos.dev =
    { pkgs, ... }:
    {
      # Com nix-direnv criando GC roots por projeto, mantemos apenas .drv leves para inspeção
      # sem reter outputs pesados de compilação globalmente em /nix/store.
      nix.settings = {
        keep-outputs = false;
        keep-derivations = true;
      };

      # Poda automática de GC roots temporários (`.direnv/` e symlinks `result*`) sem uso há 14 dias
      services.angrr = {
        enable = true;
        period = "14d";
        timer.enable = true;
      };

      # Garante que o `angrr` remova symlinks órfãos antes da coleta de lixo agendada do `nh`
      systemd.services.angrr = {
        wantedBy = [ "nh-clean.service" ];
        before = [ "nh-clean.service" ];
      };

      environment.systemPackages = with pkgs; [
        deploy-rs
        dix
        gcc
        gnumake
        just
        lixPackageSets.git.nix-eval-jobs
        lixPackageSets.git.nix-fast-build
        nix-output-monitor
        nix-tree
        nixpkgs-review
        nvd
        php
      ];
    };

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

      home.sessionVariables = {
        # O `sops` 3.13 não casa a chave SSH via `SOPS_AGE_SSH_PRIVATE_KEY_FILE`;
        # converter a ed25519 do usuário (recipient `gui_alfa`) em identidade age sob demanda.
        SOPS_AGE_KEY_CMD = "ssh-to-age -private-key -i $HOME/.ssh/id_ed25519";
        # Editores padrão (`EDITOR`/`VISUAL`/`SOPS_EDITOR`) usam o `nano`.
        SOPS_EDITOR = "nano";
      };

      programs.direnv = {
        enable = true;
        nix-direnv.enable = true;
        # Atualiza o mtime dos GC roots em `.direnv/` ao entrar no projeto para integração com `services.angrr`
        stdlib = ''
          if command -v angrr >/dev/null 2>&1; then
            source "${pkgs.angrr}/share/direnv/lib/angrr.sh"
            _angrr_auto_use "$@"
          fi
        '';
      };
    };
}
