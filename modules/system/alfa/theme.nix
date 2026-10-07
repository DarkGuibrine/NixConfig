{
  config,
  inputs,
  lib,
  ...
}:
let
  desktop = config.desktop;
  isPlasma = desktop == "kde";
  shellDesktops = [ "umbriel" "hyprland" "niri" ];
  kdeTargetDesktops = shellDesktops ++ [ "mango" ];

  # Helper: gera esquema de cores KDE a partir das cores do Stylix
  mkKdeColorScheme = c: let
    rgb = base: lib.concatStringsSep "," (
      map (ch: c."${base}-rgb-${ch}") [ "r" "g" "b" ]
    );
    p = {
      bg       = rgb "base00";
      bgAlt    = rgb "base01";
      fg       = rgb "base05";
      fgDim    = rgb "base04";
      accent   = rgb "base0D";
      link     = rgb "base0D";
      visited  = rgb "base0E";
      error    = rgb "base08";
      warn     = rgb "base09";
      ok       = rgb "base0B";
    };
    surface = {
      BackgroundNormal      = p.bg;
      BackgroundAlternate   = p.bgAlt;
      DecorationFocus       = p.accent;
      DecorationHover       = p.accent;
      ForegroundActive      = p.accent;
      ForegroundInactive    = p.fgDim;
      ForegroundLink        = p.link;
      ForegroundVisited     = p.visited;
      ForegroundNegative    = p.error;
      ForegroundNeutral     = p.warn;
      ForegroundNormal      = p.fg;
      ForegroundPositive    = p.ok;
    };
    onAccent = lib.mapAttrs (_: _: p.bg) surface;
  in {
    inherit surface onAccent;
    p = p;
  };

  # Helper: gera INI para KDE color scheme
  mkIni = sections:
    lib.concatStringsSep "\n\n" (lib.mapAttrsToList (group: kvs:
      "[${group}]\n${lib.concatStringsSep "\n" (lib.mapAttrsToList (k: v: "${k}=${v}") kvs)}"
    ) sections);

  kdeScheme = mkKdeColorScheme config.lib.stylix.colors;
  c = config.lib.stylix.colors;
  slug = c.scheme-slug;
  schemeName = c.scheme-name;
in
{
  flake-file.inputs = {
    stylix.url = "github:nix-community/stylix";
    stylix.inputs.nixpkgs.follows = "nixpkgs";
    stylix.inputs.flake-parts.follows = "flake-parts";
  };

  hosts.Alfa.nixos = { config, lib, pkgs, ... }:
  {
    imports = [ inputs.stylix.nixosModules.stylix ];

    qt = {
      enable = true;
      platformTheme = lib.mkDefault "kde";
    };

    stylix = {
      enable = true;
      autoEnable = true;
      polarity = "dark";

      image = ./theme/wallpaper.jpg;
      imageScalingMode = "fill";
      base16Scheme = ./theme/tokyo-night-moon.yaml;

      # Override cores específicas do esquema Tokyo Night Moon
      override = {
        base00 = "#1a1b26";  # background mais escuro
        base01 = "#1f2335";  # lighter background
        base0D = "#7aa2f7";  # accent blue
        base0E = "#bb9af7";  # purple
        base0B = "#9ece6a";  # green
        base08 = "#f7768e";  # red
        base09 = "#ff9e64";  # orange
        base0A = "#e0af68";  # yellow
      };

      opacity = {
        applications = 0.95;
        desktop = 1.0;
        popups = 0.95;
        terminal = 0.85;
      };

      targets = {
        # System-level targets
        plymouth.enable = true;
        console.enable = true;
        nixos-icons.enable = true;
        qt.enable = lib.mkForce false;
        gnome.enable = desktop == "gnome";
        gtk.enable = true;

        # User-level targets (via Home Manager integration)
        firefox.enable = true;
        vscode.enable = true;
        kitty.enable = true;
        foot.enable = true;
        wezterm.enable = true;
        ghostty.enable = true;
        helix.enable = true;
        neovim.enable = true;
        zed.enable = true;
        rofi.enable = true;
        waybar.enable = true;
        swaync.enable = true;
        mako.enable = true;
        dunst.enable = true;
        cava.enable = true;
        fish.enable = true;
        starship.enable = true;
        fzf.enable = true;
        lazygit.enable = true;
        tmux.enable = true;
        zellij.enable = true;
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

  hosts.Alfa.home = { config, lib, pkgs, ... }:
  {
    stylix.targets = {
      # KDE Plasma integration
      kde = {
        enable = isPlasma || builtins.elem desktop kdeTargetDesktops;
        useWallpaper = true;
        plasmaWorkspacePackage = pkgs.kdePackages.plasma-workspace;
      };

      # Noctalia shell (Hyprland/Niri/Umbriel)
      noctalia.enable = builtins.elem desktop shellDesktops;

      # Zed: forçar tema dark
      zed.colors.override = {
        __functor = _self: args:
          let
            original = config.lib.stylix.colors.__functor config.lib.stylix.colors args;
          in
          builtins.replaceStrings [ ''"appearance": "unspecified"'' ] [ ''"appearance": "dark"'' ] (
            builtins.readFile original
          );
      };

      # Hyprland: desabilitar hyprpaper (usamos wallpaper do Stylix)
      hyprland.hyprpaper.enable = false;

      # Desabilitar targets que não usamos
      vencord.enable = false;
      qt.enable = lib.mkForce false;

      # Firefox: configuração completa
      firefox = {
        enable = true;
        profiles = [ "default" ];
        userChrome = true;
        userContent = true;
      };

      # VS Code: extensão Catppuccin para ícones temáticos
      vscode = {
        enable = true;
        extensions = [ "catppuccin.catppuccin-vsc" ];
      };

      # Kitty: usar config file específico
      kitty = {
        enable = true;
        configFile = "kitty.conf";
      };

      # Helix editor
      helix = {
        enable = true;
      };

      # Neovim: usar base16.nvim
      neovim = {
        enable = true;
        plugin = "base16.nvim";
      };

      # Shell & prompt
      fish = { enable = true; };
      starship = {
        enable = true;
        configFile = "starship/starship.toml";
      };

      # Terminal tools
      cava = { enable = true; };
      fzf = { enable = true; };
      lazygit = { enable = true; };
      tmux = { enable = true; };
      zellij = { enable = true; };

      # Launchers & bars
      rofi = { enable = true; };
      waybar = { enable = true; };
      swaync = { enable = true; };
      mako = { enable = true; };
      dunst = { enable = true; };
    };

    # KDE color scheme generation (para apps Qt/GTK fora do Plasma)
    xdg.dataFile = lib.mkIf (!isPlasma) {
      "color-schemes/${slug}.colors".text = mkIni {
        General = {
          ColorScheme = slug;
          Name = schemeName;
          shadeSortColumn = "true";
        };
        "Colors:Window" = kdeScheme.surface;
        "Colors:View" = kdeScheme.surface // { BackgroundNormal = kdeScheme.p.bgAlt; };
        "Colors:Button" = kdeScheme.surface;
        "Colors:Tooltip" = kdeScheme.surface;
        "Colors:Complementary" = kdeScheme.surface;
        "Colors:Header" = kdeScheme.surface // { BackgroundNormal = kdeScheme.p.bgAlt; };
        "Colors:Header][Inactive" = kdeScheme.surface;
        "Colors:Selection" = kdeScheme.surface // kdeScheme.onAccent // {
          BackgroundNormal = kdeScheme.p.accent;
          BackgroundAlternate = kdeScheme.p.accent;
        };
        WM = {
          activeBackground = kdeScheme.p.bgAlt;
          activeBlend = kdeScheme.p.fg;
          activeForeground = kdeScheme.p.fg;
          inactiveBackground = kdeScheme.p.bg;
          inactiveBlend = kdeScheme.p.fgDim;
          inactiveForeground = kdeScheme.p.fgDim;
        };
        "ColorEffects:Disabled" = {
          Color = kdeScheme.p.fgDim;
          ColorAmount = "0";
          ColorEffect = "0";
          ContrastAmount = "0.65";
          ContrastEffect = "1";
          IntensityAmount = "0.1";
          IntensityEffect = "2";
        };
        "ColorEffects:Inactive" = {
          ChangeSelectionColor = "true";
          Color = kdeScheme.p.fgDim;
          ColorAmount = "0.025";
          ColorEffect = "2";
          ContrastAmount = "0.1";
          ContrastEffect = "2";
          Enable = "false";
          IntensityAmount = "0";
          IntensityEffect = "0";
        };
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