# Registro dendritic: cada arquivo do repositório contribui com features nomeadas
# aqui, em vez de importar módulos uns dos outros. `deferredModule` mescla por
# `imports`, então vários arquivos podem escrever na mesma feature.
{ lib, ... }:
{
  options = {
    nixos = lib.mkOption {
      type = lib.types.lazyAttrsOf lib.types.deferredModule;
      default = { };
      description = "Módulos NixOS nomeados por feature (ex.: `nixos.desktop-umbriel`).";
    };

    home = lib.mkOption {
      type = lib.types.lazyAttrsOf lib.types.deferredModule;
      default = { };
      description = "Módulos Home Manager nomeados por feature (ex.: `home.desktop-cli`).";
    };

    bundles = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule {
          options = {
            nixos = lib.mkOption {
              type = lib.types.listOf lib.types.str;
              default = [ ];
              description = "Features de `nixos` ativadas por este bundle.";
            };
            home = lib.mkOption {
              type = lib.types.listOf lib.types.str;
              default = [ ];
              description = "Features de `home` ativadas por este bundle.";
            };
          };
        }
      );
      default = { };
      description = "Agrupamentos nomeados de features (ex.: `desktop`, `dev`).";
    };
  };
}
