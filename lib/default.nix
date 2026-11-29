# Helpers puros compartilhados por NixOS e Home Manager.
# Injetado em `specialArgs.customLib` por `modules/flake/hosts.nix`.
{ lib }:
let
  # Desktops que rodam sobre greetd + Noctalia (sem display manager tradicional).
  shellDesktops = [
    "umbriel"
    "hyprland"
    "niri"
    "mango"
  ];
in
{
  inherit shellDesktops;

  # `true` quando o desktop usa greetd/greeter em vez de GDM/SDDM/plasma-login.
  isShellDesktop = desktop: builtins.elem desktop shellDesktops;

  # Caminho canônico do repositório no host (nh, git-sync, deploy local).
  flakePath = "/etc/nixos";

  # Resolve uma lista de nomes de feature contra um registro (`config.nixos`/`config.home`).
  features = registry: names: map (name: registry.${name}) names;

  inherit lib;
}
