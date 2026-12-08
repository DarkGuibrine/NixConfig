# Flatpak declarativo (nix-flatpak). Só apps do Flathub; os instalados por .flatpakref
# (Hytale, Moku) continuam manuais porque uninstallUnmanaged fica desligado.
{ inputs, ... }:
{
  flake.modules.nixos.desktop-flatpak = {
    services.flatpak.enable = true;
  };

  flake.modules.homeManager.desktop-flatpak = {
    imports = [ inputs.nix-flatpak.homeManagerModules.nix-flatpak ];

    services.flatpak = {
      packages = [
        "me.timschneeberger.GalaxyBudsClient"
        "org.vinegarhq.Sober"
      ];
      update.auto.enable = true;
    };
  };
}
