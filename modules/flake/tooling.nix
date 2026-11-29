# Tooling do repositório: formatação, devShell, pre-commit e apps de validação.
{ inputs, lib, ... }:
{
  imports = [
    inputs.treefmt-nix.flakeModule
  ]
  ++ lib.optional (inputs ? git-hooks) inputs.git-hooks.flakeModule;

  systems = [
    "x86_64-linux"
    "aarch64-linux"
  ];

  perSystem =
    {
      config,
      pkgs,
      system,
      ...
    }:
    let
      # Mesmo pipeline do CI (.forgejo/workflows/check.yml), executável localmente.
      checkScript = pkgs.writeShellApplication {
        name = "nixos-check";
        runtimeInputs = [
          pkgs.nixfmt
          pkgs.deadnix
          pkgs.statix
          pkgs.nix
          pkgs.git
        ];
        text = ''
          echo "==> nixfmt"
          find . -name '*.nix' ! -name '*hardware-configuration.nix' ! -path './.tack/*' \
            -exec nixfmt --check {} +

          echo "==> statix"
          statix check -i '.tack/**' .

          echo "==> deadnix"
          deadnix --fail --exclude '.tack/**' .

          echo "==> flake check (all systems)"
          nix flake check --no-build --all-systems

          echo "==> dry-build dos hosts"
          for host in Alfa omega; do
            echo "  - $host"
            nix build ".#nixosConfigurations.$host.config.system.build.toplevel" \
              --dry-run --no-link
          done

          echo "OK: pipeline completo passou"
        '';
      };

      # Compara a declaração de pins do tack com o lock.
      driftScript = pkgs.writeShellApplication {
        name = "nixos-drift";
        runtimeInputs = [
          pkgs.nix
          pkgs.jq
          pkgs.gnused
          pkgs.gnugrep
          pkgs.coreutils
        ];
        text = ''
          needed=$(nix eval --impure --raw --expr '
            let pins = builtins.fromTOML (builtins.readFile ./.tack/pins.toml);
            in builtins.concatStringsSep "\n"
                 (builtins.filter (n: pins.inputs.''${n} ? url) (builtins.attrNames pins.inputs))
          ' | sort)
          locked=$(jq -r 'keys[] | select(startswith("$") | not)' .tack/pins.lock.json | sort)
          missing=$(comm -23 <(printf '%s\n' "$needed") <(printf '%s\n' "$locked"))
          if [ -n "$missing" ]; then
            echo "Pins sem entrada no pins.lock.json:"
            printf '%s\n' "$missing"
            echo "Rode: nix run .#tack -- update"
            exit 1
          fi
          echo "OK: todos os pins com URL estão travados."
        '';
      };
    in
    {
      # Com o tack o flake não declara inputs, então flake-parts não consegue
      # derivar `pkgs` de `self.inputs`; apontamos para o pin do nixpkgs.
      _module.args.pkgs = inputs.nixpkgs.legacyPackages.${system};

      packages = (import ../../pkgs pkgs) // {
        # CLI pinada do tack (mesma versão que gera .tack/default.nix)
        tack = inputs.tack.packages.${system}.tack;
      };

      apps = {
        check = {
          type = "app";
          program = lib.getExe checkScript;
          meta.description = "Roda o pipeline de validação do CI localmente.";
        };
        drift = {
          type = "app";
          program = lib.getExe driftScript;
          meta.description = "Verifica se todo pin declarado está travado no lock.";
        };
        default = config.apps.check;
      };

      # statix fica no devShell porque o caminho da config de lint no treefmt-nix
      # muda entre versões. Rodar sob demanda: `nix develop -c statix check .`
      treefmt = {
        projectRootFile = "flake.nix";
        programs = {
          nixfmt.enable = true;
          # Pega o que a revisão manual não pega: argumentos de função não usados.
          deadnix.enable = true;
        };
        # `.tack/default.nix` é gerado pelo tack: não reformatar/lintar.
        settings.formatter = {
          nixfmt.excludes = [
            "**/*hardware-configuration.nix"
            ".tack/**"
          ];
          deadnix.excludes = [ ".tack/**" ];
        };
      };

      devShells.default = pkgs.mkShell {
        shellHook = lib.optionalString (inputs ? git-hooks) config.pre-commit.devShell.shellHook;
        packages = with pkgs; [
          nh
          just
          inputs.tack.packages.${system}.tack
          deploy-rs
          nixos-anywhere
          lixPackageSets.latest.nix-eval-jobs
          lixPackageSets.latest.nix-fast-build
          nix-output-monitor
          dix
          nvd
          nix-tree
          nil
          nixd
          nixfmt
          deadnix
          statix
          config.treefmt.build.wrapper
          mcp-nixos
          sops
          age
          ssh-to-age
          vulnix

          # Grafo estrutural do repositório (AGENTS.md § Protocolo de Contexto)
          graphify
          config.packages.graphify-nix
        ];
      };

      pre-commit = lib.optionalAttrs (inputs ? git-hooks) {
        check.enable = true;
        settings.hooks = {
          treefmt.enable = true;
          statix = {
            enable = true;
            # `.tack/default.nix` é gerado pelo tack e não deve ser lintado.
            settings.ignore = [ ".tack/**" ];
          };
        };
      };
    };
}
