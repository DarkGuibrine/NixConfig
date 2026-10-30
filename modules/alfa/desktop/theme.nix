{
  config,
  inputs,
  lib,
  ...
}:
let
  inherit (config) desktop;
  isPlasma = desktop == "kde";

  # Plasma usa o look-and-feel; nos outros o alvo só escreve em /etc/xdg o que
  # os apps Qt leem.
  kdeTargetDesktops = [
    "hyprland"
    "kde"
    "mango"
    "niri"
    "umbriel"
  ];
in
{
  hosts.Alfa = {
    nixos =
      {
        config,
        pkgs,
        ...
      }:
      {
        imports = [ inputs.stylix.nixosModules.stylix ];

        fonts = {
          fontconfig.enable = true;
          packages = with pkgs; [
            nerd-fonts.ubuntu-mono
            nerd-fonts.dejavu-sans-mono
            nerd-fonts.fira-code
            nerd-fonts.overpass
            noto-fonts
            liberation_ttf
            dejavu_fonts
          ];
        };

        stylix = {
          enable = true;
          polarity = "dark";

          image = ./theme/wallpaper.jpg;
          imageScalingMode = "fill";
          base16Scheme = ./theme/tokyo-night-moon.yaml;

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
          targets = {
            gtk.enable = true;
            gnome.enable = desktop == "gnome";
            plymouth.enable = config.boot.plymouth.enable or false;
            grub.enable = config.boot.loader.grub.enable or false;
            console.enable = true;
            limine.enable = true;
            qt.enable = false;
          };
        };

        qt = {
          enable = true;
          platformTheme = lib.mkIf (desktop != "cosmic") (lib.mkDefault "kde");
        };
      };

    home =
      { pkgs, ... }:
      {
        stylix = {
          # Com autoEnable = false, desativamos todos os alvos por padrão.
          # Isso elimina blacklist manual, evita alvos quebrados/depreciados
          # e dá controle explícito sobre o que é estilizado.
          autoEnable = false;

          targets = {
            # Alvos de Sistema e Desktop
            gtk.enable = true;
            kde = {
              enable = builtins.elem desktop kdeTargetDesktops;
              useWallpaper = isPlasma;
              plasmaWorkspacePackage = lib.mkIf isPlasma pkgs.kdePackages.plasma-workspace;
            };
            hyprland.enable = desktop == "hyprland";
            noctalia.enable = true;

            # Terminal & Shell
            kitty.enable = true;
            fish.enable = true;
            starship.enable = true;
            fzf.enable = true;

            # Utilitários CLI / TUI
            btop.enable = true;
            bat.enable = true;
            lazygit.enable = true;
            cava = {
              enable = true;
              rainbow.enable = true;
            };

            # GUI Apps & Mídia
            zen-browser.enable = true;
            zed.enable = true;
            mpv.enable = true;
            mangohud.enable = true;
            nixcord.enable = true;
          };
        };
      };
  };
}
