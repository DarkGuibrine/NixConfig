{
  config,
  inputs,
  ...
}:
let
  desktop = config.desktop;
  isPlasma = desktop == "kde";
  shellDesktops = [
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
        platformTheme = lib.mkDefault "kde";
      };

      stylix = {
        enable = true;
        autoEnable = true;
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

        targets = {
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
      slug = c.scheme-slug; # base16.nix já normaliza o nome do esquema

      # O .colors do KDE quer "r,g,b"; o Stylix expõe isso em baseXX-rgb-{r,g,b}.
      rgb =
        base:
        lib.concatStringsSep "," (
          map (ch: c."${base}-rgb-${ch}") [
            "r"
            "g"
            "b"
          ]
        );

      # Paleta semântica única — todos os grupos do KDE saem daqui.
      p = {
        bg = rgb "base00";
        bgAlt = rgb "base01";
        fg = rgb "base05";
        fgDim = rgb "base04";
        accent = rgb "base0D";
        link = rgb "base0D";
        visited = rgb "base0E";
        error = rgb "base08";
        warn = rgb "base09";
        ok = rgb "base0B";
      };

      surface = {
        BackgroundNormal = p.bg;
        BackgroundAlternate = p.bgAlt;
        DecorationFocus = p.accent;
        DecorationHover = p.accent;
        ForegroundActive = p.accent;
        ForegroundInactive = p.fgDim;
        ForegroundLink = p.link;
        ForegroundVisited = p.visited;
        ForegroundNegative = p.error;
        ForegroundNeutral = p.warn;
        ForegroundNormal = p.fg;
        ForegroundPositive = p.ok;
      };

      # Sobre o fundo de destaque nenhum tom semântico da base16 tem contraste
      # (todos são claros), então a seleção escreve tudo em base00.
      onAccent = {
        ForegroundActive = p.bg;
        ForegroundInactive = p.bg;
        ForegroundLink = p.bg;
        ForegroundNegative = p.bg;
        ForegroundNeutral = p.bg;
        ForegroundNormal = p.bg;
        ForegroundPositive = p.bg;
        ForegroundVisited = p.bg;
      };

      # Renderizador próprio: o `toINI` do nixpkgs descarta seções com `]` no
      # nome, que é o caso do `Colors:Header][Inactive` do Breeze.
      pairs = kvs: lib.concatStringsSep "\n" (lib.mapAttrsToList (k: v: "${k}=${v}") kvs);
      ini =
        sections:
        lib.concatStringsSep "\n\n" (lib.mapAttrsToList (group: kvs: "[${group}]\n${pairs kvs}") sections);
    in
    {
      # `autoEnable` já liga todo target cujo módulo do home-manager esteja
      # ativo, então aqui só vai o que é condicional ao desktop ou o que
      # precisa ser desligado. Ligar o target não liga o programa: cada um
      # continua exigindo `programs.<x>.enable`.
      stylix.targets = {
        kde = {
          enable = isPlasma || builtins.elem desktop kdeTargetDesktops;
          useWallpaper = true;
          plasmaWorkspacePackage = pkgs.kdePackages.plasma-workspace;
        };
        noctalia.enable = builtins.elem desktop shellDesktops;
        # O wallpaper é do Noctalia; deixar o Stylix ligar o hyprpaper faria os
        # dois daemons brigarem pelo mesmo monitor.
        hyprland.hyprpaper.enable = false;
        # Equibop é um fork do Vencord com diretório de tema próprio, então o
        # `Vencord/themes/` que o Stylix escreve não é lido por ninguém.
        vencord.enable = false;
        # `kde` e `qt` do Stylix não aceitam override de cor, só decoração e
        # wallpaper — o esquema de verdade é gerado à mão no fim do arquivo.
        qt.enable = lib.mkForce false;
      };

      xdg.dataFile = lib.mkIf (!isPlasma) {
        "color-schemes/${slug}.colors".text = ini {
          General = {
            ColorScheme = slug;
            Name = c.scheme-name;
            shadeSortColumn = "true";
          };
          "Colors:Window" = surface;
          # Views e cabeçalhos mais escuros que janelas, como no Breeze.
          "Colors:View" = surface // {
            BackgroundNormal = p.bgAlt;
          };
          "Colors:Button" = surface;
          "Colors:Tooltip" = surface;
          "Colors:Complementary" = surface;
          "Colors:Header" = surface // {
            BackgroundNormal = p.bgAlt;
          };
          "Colors:Header][Inactive" = surface;
          "Colors:Selection" =
            surface
            // onAccent
            // {
              BackgroundNormal = p.accent;
              BackgroundAlternate = p.accent;
            };
          WM = {
            activeBackground = p.bgAlt;
            activeBlend = p.fg;
            activeForeground = p.fg;
            inactiveBackground = p.bg;
            inactiveBlend = p.fgDim;
            inactiveForeground = p.fgDim;
          };
          "ColorEffects:Disabled" = {
            Color = p.fgDim;
            ColorAmount = "0";
            ColorEffect = "0";
            ContrastAmount = "0.65";
            ContrastEffect = "1";
            IntensityAmount = "0.1";
            IntensityEffect = "2";
          };
          "ColorEffects:Inactive" = {
            ChangeSelectionColor = "true";
            Color = p.fgDim;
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
