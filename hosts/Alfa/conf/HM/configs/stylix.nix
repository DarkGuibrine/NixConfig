{ config, pkgs, inputs, ... }: {
  imports = [
    inputs.stylix.homeModules.stylix
  ];

  stylix = {
    enable = true;
    polarity = "dark";
    base16Scheme = ../../monochrome.yaml;
  };
}
