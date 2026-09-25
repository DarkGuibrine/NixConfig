{
  config,
  lib,
  inputs,
  ...
}:
let
  desktop = config.desktop;
  isPlasma = desktop == "kde";
  shellDesktops = [
    "noctalia"
    "umbriel"
    "hyprland"
    "niri"
  ];
  kdeTargetDesktops = shellDesktops ++ [ "mango" ];
in
{
  flake-file.inputs = {
    stylix.url = "github:nix-community/stylix";
    stylix.inputs.nixpkgs.follows = "nixpkgs";
    stylix.inputs.flake-parts.follows = "flake-parts";
  };

  hosts.Alfa.nixos =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      imports = [ inputs.stylix.nixosModules.stylix ];

      qt = {
        enable = true;
        platformTheme = "kde";
      };

      stylix = {
        enable = true;
        autoEnable = true;
        polarity = "dark";

        image = ./theme/wallpaper.jpg;
        imageScalingMode = "fill";
        base16Scheme = ./theme/tokyo-night-moon.yaml;

        override = { };

        opacity = {
          applications = 0.95;
          desktop = 1.0;
          popups = 0.95;
          terminal = 0.85;
        };

        targets = {
          grub.enable = true;
          plymouth.enable = true;
          console.enable = true;
          nixos-icons.enable = true;
          qt.enable = lib.mkForce false;
          gnome.enable = desktop == "gnome";
          gtk.enable = true;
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
          serif = config.stylix.fonts.sansSerif;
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
        };
      };

      stylix.homeManagerIntegration = {
        autoImport = true;
        followSystem = true;
      };
    };

  hosts.Alfa.home =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      c = config.lib.stylix.colors;
      slug = lib.concatStrings (lib.filter lib.isString (builtins.split "[^a-zA-Z]" c.scheme));

      triple =
        name:
        lib.concatStringsSep "," (
          map (v: c."${name}-rgb-${v}") [
            "r"
            "g"
            "b"
          ]
        );
      colors' = builtins.listToAttrs (
        map (num: {
          name = "base0${lib.toHexString num}";
          value = triple "base0${lib.toHexString num}";
        }) (lib.range 0 15)
      );
      kdecolors = with colors'; {
        BackgroundNormal = base00;
        BackgroundAlternate = base01;
        DecorationFocus = base0D;
        DecorationHover = base0D;
        ForegroundNormal = base05;
        ForegroundActive = base05;
        ForegroundInactive = base05;
        ForegroundLink = base05;
        ForegroundVisited = base05;
        ForegroundNegative = base08;
        ForegroundNeutral = base0D;
        ForegroundPositive = base0B;
      };
      fmtTop = lib.generators.toINI { };
    in
    {
      stylix.targets = {
        kde = {
          enable = isPlasma || builtins.elem desktop kdeTargetDesktops;
          useWallpaper = true;
          plasmaWorkspacePackage = pkgs.kdePackages.plasma-workspace;
        };
        qt.enable = lib.mkForce false;
        gtk.enable = true;
        noctalia.enable = builtins.elem desktop shellDesktops;
        kitty.enable = true;
        waybar.enable = !isPlasma;
        fish.enable = true;
        starship.enable = true;
        fzf.enable = true;
        btop.enable = true;
        mpv.enable = true;
        mangohud.enable = true;
        lazygit.enable = true;
        zed.enable = true;
        opencode.enable = true;
        zen-browser.enable = true;
      };

      xdg.dataFile = lib.mkIf (!isPlasma) {
        "color-schemes/${slug}.colors".text = fmtTop {
          General = {
            ColorScheme = slug;
            Name = c.scheme;
          };
          "Colors:Window" = kdecolors;
          "Colors:View" = kdecolors;
          "Colors:Button" = kdecolors;
          "Colors:Tooltip" = kdecolors;
          "Colors:Complementary" = kdecolors;
          "Colors:Selection" =
            kdecolors
            // (with colors'; {
              BackgroundNormal = base0D;
              BackgroundAlternate = base0D;
              ForegroundNormal = base00;
              ForegroundActive = base00;
              ForegroundInactive = base00;
              ForegroundLink = base00;
              ForegroundVisited = base00;
            });
        };
      };

      xdg.configFile = lib.mkIf (!isPlasma) {
        "kdeglobals".text = ''
          [General]
          ColorScheme=${slug}
          [UiSettings]
          ColorScheme=${slug}
          [Icons]
          Theme=Papirus-Dark
        '';
      };

      home.sessionVariables = lib.mkIf (!isPlasma) {
        QT_QPA_PLATFORMTHEME = lib.mkDefault "kde";
      };
    };
}
