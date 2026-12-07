{ inputs, ... }:
{
  flake.modules.nixos.linuxtoys = {
    imports = [ inputs.linuxtoys.nixosModules.default ];

    # LinuxToys (catálogo de apps/tweaks/scripts) em modo declarativo: o módulo do
    # flake só adiciona o pacote ao perfil do sistema, levando junto o runtime
    # GTK/Python e o wrapper — nenhum self-update é feito fora do Nix.
    # Disponível também como TUI/CLI (`linuxtoys --tui`), por isso vale no omega.
    programs.linuxtoys.enable = true;
  };
}
