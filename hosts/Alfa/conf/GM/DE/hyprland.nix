{ pkgs, inputs, ... }:
{
  # Wiki NixOS (Hyprland Flake > Cachix): cache ANTES de usar o pacote do flake,
  # senão recompila Hyprland + mesa + deps localmente a cada update.
  nix.settings = {
    substituters = [ "https://hyprland.cachix.org" ];
    trusted-public-keys = [ "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc=" ];
  };

  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
    # Flake oficial (inputs.hyprland segue seu nixpkgs/chaotic).
    # portalPackage em sync com package (exigência da wiki).
    package = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;
    portalPackage = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland;
  };

  services.dbus.enable = true;
  security.polkit.enable = true;
  programs.xwayland.enable = true;
  programs.kdeconnect.enable = true;
  programs.dconf.enable = true;

  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;
  programs.seahorse.enable = true;

  environment.systemPackages = with pkgs; [
    dgop
    kitty
    kdePackages.dolphin
    grim
    slurp
    wl-clipboard
    playerctl
    brightnessctl
  ];

  # Wiki NixOS: Electron/Wayland system-wide (HM já tem o sessionVariable por usuário)
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  # Wiki Hyprland-on-NixOS: portal FileChooser em GTK, resto no Hyprland
  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-hyprland
      xdg-desktop-portal-gtk
    ];
    config.common = {
      default = "*";
      "org.freedesktop.impl.portal.FileChooser" = "gtk";
    };
  };
}
