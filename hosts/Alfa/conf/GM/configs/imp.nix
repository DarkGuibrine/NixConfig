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
    ./gpu.nix
    ./ollama.nix
    ./patchs.nix
    ./self-host.nix
    ./stylix.nix
    ./virtualization.nix
  ];
}
