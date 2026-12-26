{ inputs, lib, ... }:
{
  flake.modules.nixos.desktop-theme =
    { config, pkgs, ... }:
    let
      isGnome = config.host.desktop == "gnome";
      isCosmic = config.host.desktop == "cosmic";
    in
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
        autoEnable = false;
        # Preserva os overlays que antes vinham junto com autoEnable = true
        # (nixos-icons estilizado e styles system-wide do gtksourceview).
        overlays.enable = true;
        polarity = "dark";

        image = ./assets/wallpaper.jpg;
        imageScalingMode = "fill";
        base16Scheme = ./assets/tokyo-night-moon.yaml;

        opacity = {
          applications = 0.95;
          desktop = 0.85;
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
          console.enable = true;
          font-packages.enable = true;
          fontconfig.enable = true;
          gtk.enable = true;
          gtksourceview.enable = true;
          nixos-icons.enable = true;
          gnome.enable = isGnome;
          plymouth.enable = config.boot.plymouth.enable or false;
          grub.enable = config.boot.loader.grub.enable or false;
          limine.enable = config.boot.loader.limine.enable or false;
          qt.enable = false;
          fish.enable = false;
        };
      };

      qt = {
        enable = true;
        platformTheme = lib.mkIf (!isCosmic) (lib.mkDefault "kde");
      };
    };
  flake.modules.homeManager.desktop-theme = _: {
    stylix = {
      # Com autoEnable = false, desativamos todos os alvos por padrão.
      # Isso elimina blacklist manual, evita alvos quebrados/depreciados
      # e dá controle explícito sobre o que é estilizado.
      autoEnable = false;

      targets = {
        font-packages.enable = true;
        fontconfig.enable = true;
        x11.enable = true;
        gtk = {
          enable = true;
          flatpakSupport.enable = true;
        };
        gtksourceview.enable = true;
        kde = {
          # Todos os compositores usam apps Qt; só o Plasma aplica o look-and-feel.
          enable = true;
          useWallpaper = lib.mkDefault false;
        };

        kitty.enable = true;
        fish.enable = true;
        starship.enable = true;
        fzf.enable = true;
        vivid.enable = true;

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

        # GUI Apps & Mídia (`mangohud` permanece desligado pois o layout custom é gerenciado em `modules/gaming/mangohud.nix`)
        zen-browser.enable = true;
        zed.enable = true;
        mpv.enable = true;
      };
    };
  };
}
