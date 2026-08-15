{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
{
  home.sessionVariables = {
    COSMIC_DATA_CONTROL_ENABLED = "1";
  };

  # COSMIC não tem módulo home-manager oficial ainda
  # Configurações de usuário vão em ~/.config/cosmic/ (RON files)
  # Use xdg.configFile para versionar se quiser:
  # xdg.configFile."cosmic/com.system76.CosmicPanel.Panel".source = ./cosmic-panel.ron;
}
