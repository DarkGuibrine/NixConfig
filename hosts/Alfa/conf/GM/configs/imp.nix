{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  imports = [
    ./cfsystem.nix
    ./nixhelper.nix
    ./nvidia.nix
    #./ollama.nix
    ./patchs.nix
    ./self-host.nix
    ./stylix.nix
  ];
}
