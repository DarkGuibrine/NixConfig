{ inputs, ... }:
{
  imports = [
    inputs.ryoku.nixosModules.default
  ];

  # Módulo oficial: nix/modules/ryoku.nix
  # Opções: programs.ryoku.{enable, shell ("fish"|"zsh"), updateFlake, updateInput}
  programs.ryoku = {
    enable = true;
    shell = "fish";
    updateFlake = "/etc/nixos";
    updateInput = "ryoku";
  };

  # O módulo já força Hyprland/portal do lock dele (ABI), liga
  # PipeWire, NetworkManager (mkDefault), Bluetooth, SDDM tema "ryoku".
  # Não habilite noctalia-greeter / umbriel junto — troque via active.nix.
}
