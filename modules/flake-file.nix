{ inputs, ... }:
{
  imports = [
    inputs.flake-file.flakeModules.dendritic
    inputs.treefmt-nix.flakeModule
  ];

  systems = [
    "x86_64-linux"
    "aarch64-linux"
  ];

  flake-file.description = "NixConfig - Desktop Alfa + VPS omega";

  flake-file.outputs = ''
    inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules)
  '';

  flake-file.inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    flake-file.url = "github:denful/flake-file";
    import-tree.url = "github:denful/import-tree";
    treefmt-nix.url = "github:numtide/treefmt-nix";
    treefmt-nix.inputs.nixpkgs.follows = "nixpkgs";
    mcp-nixos.url = "github:utensils/mcp-nixos";
    optiscaler-client = {
      url = "github:Optiscaler-Client/Optiscaler-Client";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  perSystem =
    {
      pkgs,
      config,
      inputs',
      ...
    }:
    {
      # statix fica no devShell porque o caminho da config de lint no treefmt-nix
      # muda entre versões. Rodar sob demanda: `nix develop -c statix check .`
      treefmt = {
        projectRootFile = "flake.nix";
        programs.nixfmt.enable = true;
        # Pega o que a revisão manual não pega: argumentos de função não usados.
        programs.deadnix.enable = true;
        settings.formatter.nixfmt.excludes = [
          "**/hardware-configuration.nix"
        ];
      };
      devShells.default = pkgs.mkShell {
        packages = with pkgs; [
          nh
          nil
          nixfmt
          deadnix
          statix
          config.treefmt.build.wrapper
          inputs'.mcp-nixos.packages.default
        ];
      };
    };
}
