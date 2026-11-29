_: {
  home.desktop-gnome = {
    dconf.enable = true;

    # Alvos do Stylix que só existem no GNOME.
    stylix.targets = {
      gnome.enable = true;
      forge.enable = true;
    };
  };
}
