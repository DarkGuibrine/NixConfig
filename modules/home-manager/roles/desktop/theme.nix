{
  config,
  lib,
  ...
}:
let
  inherit (config) desktop;
  isPlasma = desktop == "kde";
  isGnome = desktop == "gnome";
  isNoctaliaDesktop = builtins.elem desktop [
    "hyprland"
    "mango"
    "niri"
    "umbriel"
  ];

  # Plasma usa o look-and-feel; nos outros o alvo só escreve o que os apps Qt leem.
  kdeTargetDesktops = [
    "hyprland"
    "kde"
    "mango"
    "niri"
    "umbriel"
  ];
in
{
  roles.desktop.home =
    { pkgs, ... }:
    {
      stylix = {
        # Com autoEnable = false, desativamos todos os alvos por padrão.
        # Isso elimina blacklist manual, evita alvos quebrados/depreciados
        # e dá controle explícito sobre o que é estilizado.
        autoEnable = false;

        targets = {
          # Alvos de Sistema e Desktop
          font-packages.enable = true;
          fontconfig.enable = true;
          x11.enable = true;
          gtk = {
            enable = true;
            flatpakSupport.enable = true;
          };
          gtksourceview.enable = true;
          kde = {
            enable = builtins.elem desktop kdeTargetDesktops;
            useWallpaper = isPlasma;
            plasmaWorkspacePackage = lib.mkIf isPlasma pkgs.kdePackages.plasma-workspace;
          };
          gnome.enable = isGnome;
          forge.enable = isGnome;
          hyprland.enable = desktop == "hyprland";
          noctalia.enable = isNoctaliaDesktop;

          # Terminal & Shell
          kitty.enable = true;
          fish.enable = true;
          starship.enable = true;
          fzf.enable = true;
          vivid.enable = true;

          # Utilitários CLI / TUI & Agentes IA
          btop.enable = true;
          bat.enable = true;
          lazygit.enable = true;
          opencode.enable = true;
          yazi.enable = true;
          zellij.enable = true;
          cava = {
            enable = true;
            rainbow.enable = true;
          };

          # GUI Apps & Mídia (`mangohud` permanece desligado pois o layout custom é gerenciado em `roles/gaming.nix`)
          zen-browser.enable = true;
          zed.enable = true;
          mpv.enable = true;
          nixcord.enable = true;
        };
      };
    };
}
