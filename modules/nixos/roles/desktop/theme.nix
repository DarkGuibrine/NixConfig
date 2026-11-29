{
  config,
  inputs,
  lib,
  ...
}:
let
  inherit (config) desktop;
  isGnome = desktop == "gnome";
in
{
  nixos.desktop-theme =
    {
      config,
      pkgs,
      ...
    }:
    {
      imports = [ inputs.stylix.nixosModules.stylix ];

      fonts = {
        fontconfig = {
          enable = true;
          antialias = true;
          hinting = {
            enable = true;
            style = "slight";
          };
          subpixel = {
            rgba = "rgb";
            lcdfilter = "default";
          };
        };
        packages = with pkgs; [
          nerd-fonts.ubuntu-mono
          nerd-fonts.dejavu-sans-mono
          nerd-fonts.fira-code
          nerd-fonts.overpass
          noto-fonts
          noto-fonts-cjk-sans
          liberation_ttf
          dejavu_fonts
        ];
      };

      stylix = {
        enable = true;
        polarity = "dark";

        image = ../../../home-manager/roles/desktop/assets/wallpaper.jpg;
        imageScalingMode = "fill";
        base16Scheme = ../../../home-manager/roles/desktop/assets/tokyo-night-moon.yaml;

        opacity = {
          applications = 0.95;
          desktop = 1.0;
          popups = 0.95;
          terminal = 0.85;
        };

        icons = {
          enable = true;
          package = pkgs.papirus-icon-theme;
          dark = "Papirus-Dark";
          light = "Papirus-Light";
        };

        cursor = {
          package = pkgs.bibata-cursors;
          name = "Bibata-Modern-Classic";
          size = 24;
        };

        fonts = {
          sansSerif = {
            package = pkgs.nerd-fonts.ubuntu-sans;
            name = "UbuntuSans Nerd Font";
          };
          monospace = {
            package = pkgs.nerd-fonts.jetbrains-mono;
            name = "JetBrainsMono Nerd Font";
          };
          emoji = {
            package = pkgs.noto-fonts-color-emoji;
            name = "Noto Color Emoji";
          };
          sizes = {
            applications = 10;
            desktop = 10;
            popups = 10;
            terminal = 11;
          };
          serif = config.stylix.fonts.sansSerif;
        };

        # `qt` desligado de propósito: força `qt.style = "kvantum"`, que quebra
        # serviços do systemd (nix-community/home-manager#6565).
        # `fish` desligado no NixOS porque já é estilizado pelo Home Manager,
        # evitando rodar o script `base16-fish` duas vezes a cada sessão.
        targets = {
          gtk.enable = true;
          gnome.enable = isGnome;
          plymouth.enable = config.boot.plymouth.enable or false;
          grub.enable = config.boot.loader.grub.enable or false;
          limine.enable = config.boot.loader.limine.enable or false;
          console.enable = true;
          qt.enable = false;
          fish.enable = false;
        };
      };

      qt = {
        enable = true;
        platformTheme = lib.mkIf (desktop != "cosmic") (lib.mkDefault "kde");
      };
    };
}
