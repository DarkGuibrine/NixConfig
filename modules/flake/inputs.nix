# Inputs agora vivem em `.tack/pins.toml` (ver `tack update`). Este módulo cuida
# apenas de systems, treefmt, devShell e pre-commit.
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
    lib.mkMerge [
      {
        # Com o tack o flake não declara inputs, então flake-parts não consegue
        # derivar `pkgs` de `self.inputs`; apontamos para o pin do nixpkgs.
        _module.args.pkgs = inputs.nixpkgs.legacyPackages.${system};
      }
      {
        packages = (import ../../pkgs pkgs) // {
          # CLI pinada do tack (mesma versão que gera .tack/default.nix)
          tack = inputs.tack.packages.${system}.tack;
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

            # Grafo estrutural do repositório (AGENTS.md § Protocolo de Contexto)
            graphify
            config.packages.graphify-nix
          ];
        };
      }
      (lib.optionalAttrs (inputs ? git-hooks) {
        # Git hooks automáticos (instala ao entrar no `nix develop` / `direnv`)
        pre-commit = {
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
      })
    ];
}
