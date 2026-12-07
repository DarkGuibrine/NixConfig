# Registro dendritic: cada arquivo contribui com `flake.modules.nixos.<feature>` e/ou
# `flake.modules.homeManager.<feature>`; definições do mesmo nome em arquivos
# diferentes se mesclam.
{ inputs, ... }:
{
  imports = [ inputs.flake-parts.flakeModules.modules ];
}
