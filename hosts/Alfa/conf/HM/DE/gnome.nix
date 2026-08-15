{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
{
  # GNOME user config via home-manager
  programs.gnome = {
    enable = true;
    terminal = pkgs.gnome-terminal;
    keyring.enable = true;
  };

  gnome = {
    terminal = pkgs.gnome-terminal;
    keyring.enable = true;
  };
}
