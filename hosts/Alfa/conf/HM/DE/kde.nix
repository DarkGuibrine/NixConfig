{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
{
  # KDE Plasma user config via home-manager
  # Mínimo - a maior parte da config KDE é system-level
  xdg.configFile."kdeglobals".text = ''
    [General]
    TerminalApplication=kitty
  '';
}
