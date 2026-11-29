# Perfil gráfico completo do Alfa. Trocar de compositor = trocar a entrada
# `desktop-<wm>` nesta lista (e a correspondente em `home`).
_: {
  bundles.desktop = {
    nixos = [
      "desktop-greeter"
      "desktop-caches"
      "desktop-apps"
      "desktop-network"
      "desktop-theme"
      "luciole"
      "desktop-noctalia"
      "desktop-umbriel"
    ];
    home = [
      "desktop-shell"
      "desktop-cli"
      "desktop-kitty"
      "desktop-media"
      "desktop-network"
      "desktop-social"
      "desktop-theme"
      "desktop-zen"
      "desktop-luciole"
      "desktop-noctalia"
      "desktop-umbriel"
    ];
  };
}
