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
<<<<<<< HEAD
=======
    #./ollama.nix
>>>>>>> d3efcba (.)
    ./patchs.nix
    ./self-host.nix
  ];
}
