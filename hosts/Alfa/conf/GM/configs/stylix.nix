{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  imports = [
    inputs.stylix.nixosModules.stylix
  ];

  stylix = {
    enable = true;
    polarity = "dark";
    base16Scheme = ../../monochrome.yaml;
  };

}
