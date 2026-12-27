# Tooling do repositório: formatação, devShell, pre-commit e apps de validação.
{
  config,
  inputs,
  lib,
  ...
}:
let
  flakeOverlays = [ config.flake.overlays.default ];
in
{
  imports = [
    inputs.treefmt-nix.flakeModule
    inputs.git-hooks.flakeModule
  ];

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
          # shellcheck disable=SC2016
          needed=$(nix eval --impure --raw --expr '
            let pins = builtins.fromTOML (builtins.readFile ./.tack/pins.toml);
            in builtins.concatStringsSep "\n"
                 (builtins.filter (n: pins.inputs.''${n} ? url) (builtins.attrNames pins.inputs))
          ' | sort)
          locked=$(jq -r 'keys[] | select(startswith("$") | not)' .tack/pins.lock.json | sort)
          missing=$(comm -23 <(printf '%s\n' "$needed") <(printf '%s\n' "$locked"))
          extra=$(comm -13 <(printf '%s\n' "$needed") <(printf '%s\n' "$locked"))
          status=0
          if [ -n "$missing" ]; then
            echo "Pins sem entrada no pins.lock.json:"
            printf '%s\n' "$missing"
            status=1
          fi
          if [ -n "$extra" ]; then
            echo "Pins no lock sem declaração em pins.toml:"
            printf '%s\n' "$extra"
            status=1
          fi
          if [ "$status" -ne 0 ]; then
            echo "Rode: nix run .#tack -- update"
            exit 1
          fi
          echo "OK: pins.toml e pins.lock.json estão sincronizados."
        '';
      };
    in
    {
      # Com o tack o flake não declara inputs, então flake-parts não consegue
      # derivar `pkgs` de `self.inputs`; apontamos para o pin do nixpkgs com
      # o overlay do flake para que devShell/packages herdem overlays (ex.: mcp-nixos).
      _module.args.pkgs = import inputs.nixpkgs {
        inherit system;
        overlays = flakeOverlays;
      };

      # CLI pinada do tack (mesma versão que gera .tack/default.nix)
      packages.tack = inputs.tack.packages.${system}.tack;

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
        inherit (config.pre-commit.devShell) shellHook;
        packages = with pkgs; [
          nh
          just
          inputs.tack.packages.${system}.tack
          deploy-rs
          nixos-anywhere
          lixPackageSets.git.nix-eval-jobs
          lixPackageSets.git.nix-fast-build
          nix-output-monitor
          dix
          nvd
          nix-tree
          nil
          nixd
          nixfmt
          deadnix
          statix
          shellcheck
          config.treefmt.build.wrapper
          mcp-nixos
          sops
          age
          ssh-to-age
          vulnix
        ];
      };

      pre-commit = {
        check.enable = true;
        settings.hooks = {
          treefmt.enable = true;
          statix = {
            enable = true;
            # `.tack/default.nix` é gerado pelo tack e não deve ser lintado.
            settings.ignore = [ ".tack/**" ];
          };
          shellcheck.enable = true;
        };
      };
    };
}
