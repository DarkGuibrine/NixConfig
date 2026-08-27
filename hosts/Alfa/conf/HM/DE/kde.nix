{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
{
  # KDE Plasma user config via home-manager
  # Mínimo - a maior parte da config KDE é system-level.
  # O color scheme do Dolphin/KDE é gerado centralmente em HM/configs/stylix.nix
  # (kdeglobals + color-schemes/Stylix.colors), então não duplicamos aqui.
}
