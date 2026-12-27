# Flatpak nativo no NixOS (apps instalados manualmente/Flathub continuam funcionando).
{
  flake.modules.nixos.desktop-flatpak = {
    services.flatpak.enable = true;
  };
}
