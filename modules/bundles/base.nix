# Camada base aplicada a todo host: Nix, segurança, shell e serviços comuns.
_: {
  bundles.base = {
    nixos = [
      "base"
      "nix"
      "caches"
      "linuxtoys"
      "security"
      "services"
      "shell"
    ];
    home = [ "base" ];
  };
}
