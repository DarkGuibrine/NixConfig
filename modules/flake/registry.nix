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
  };
}
