{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{


  imports = [
    inputs.dms.nixosModules.dank-material-shell
    inputs.dms.nixosModules.greeter
  ];

}
