{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  stylix.targets.niri.enable = true;

  programs.niri.settings = {
    spawn-at-startup = [
      { command = [ "noctalia" ]; }
    ];
    binds = {
      "Mod+T".action.spawn = [ "kitty" ];
    };
  };

}
