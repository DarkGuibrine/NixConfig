{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{
  imports = [
    inputs.zen-browser.homeModules.default
  ];

  programs.zen-browser = {
    enable = true;
    profiles = {
      "Default Profile" = {
        id = 0;
        isDefault = true;
        path = "bjp5ke27.Default Profile";
      };
    };
  };

  stylix.targets.zen-browser = {
    enableCss = true;
    profileNames = [ "Default Profile" ];
  };
}
