{
  config,
  inputs,
  lib,
  ...
}:
let
  desktop = config.desktop;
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
  hosts.Alfa.nixos =
    {
      config,
      pkgs,
      ...
    }:
    {
      imports = [ inputs.stylix.nixosModules.stylix ];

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

        targets.gtk.enable = true;
        targets.gnome.enable = desktop == "gnome";
        targets.plymouth.enable = config.boot.plymouth.enable or false;
        targets.grub.enable = config.boot.loader.grub.enable or false;
        targets.console.enable = true;
      };

      # Desligado de propósito: força `qt.style = "kvantum"`, que quebra
      # serviços do systemd (nix-community/home-manager#6565).
      stylix.targets.qt.enable = false;

      qt = {
        enable = true;
        platformTheme = "kde";
      };
    };

  hosts.Alfa.home =
    { pkgs, ... }:
    {
      stylix = {
        image = ./theme/wallpaper.jpg;
        cursor = {
          package = pkgs.bibata-cursors;
          name = "Bibata-Modern-Classic";
          size = 24;
        };
        targets = {
          qt.enable = false; # o alvo HM se auto-habilita; sem isto instala Kvantum

          kde = {
            enable = builtins.elem desktop kdeTargetDesktops;
            useWallpaper = isPlasma;
            plasmaWorkspacePackage = lib.mkIf isPlasma pkgs.kdePackages.plasma-workspace;
          };

          hyprpaper.enable = false; # o wallpaper é do Noctalia

          # Targets que você usa (explícitos para garantir)
          hyprland.enable = desktop == "hyprland";
          kitty.enable = true;
          zen-browser.enable = true;
          starship.enable = true;
          btop.enable = true;
          bat.enable = true;
          lazygit.enable = true;
          fzf.enable = true;
          fish.enable = true;
          zed.enable = true;

          # Desabilitados (você usa Noctalia, não usa, ou quebram com versões novas)
          opencode.enable = false; # Stylix ainda escreve em programs.opencode.tui (depreciado no OpenCode 2)
          helix.enable = false;
          neovim.enable = false;
          yazi.enable = false;
          firefox.enable = false;
          librewolf.enable = false;
          floorp.enable = false;
          vscode.enable = false;
          vscodium.enable = false;
          qutebrowser.enable = false;
          rofi.enable = false;
          waybar.enable = false;
          swaync.enable = false;
          mako.enable = false;
          dunst.enable = false;
          fnott.enable = false;
          swaylock.enable = false;
          hyprlock.enable = false;
          alacritty.enable = false;
          foot.enable = false;
          ghostty.enable = false;
          wezterm.enable = false;
          tmux.enable = false;
          zellij.enable = false;
        };
      };
    };
}