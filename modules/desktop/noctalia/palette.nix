# Paleta Format 2 (dark + light) derivada do Stylix, templates e wallpaper do Noctalia.
{ lib, ... }:
{
  flake.modules.homeManager.desktop-noctalia =
    { osConfig, config, ... }:
    let
      darkColors = config.lib.stylix.colors.withHashtag;
      lightColors =
        (config.stylix.base16.mkSchemeAttrs ../assets/tokyo-night-moon-light.yaml).withHashtag;
      isUmbriel = osConfig.host.desktop == "umbriel";
      isNiri = osConfig.host.desktop == "niri";

      mkVariant = c: {
        primary = c.base0D;
        on_primary = c.base00;
        secondary = c.base0E;
        on_secondary = c.base00;
        tertiary = c.base0C;
        on_tertiary = c.base00;
        error = c.base08;
        on_error = c.base00;
        surface = c.base00;
        on_surface = c.base05;
        surface_container = c.base01;
        on_surface_variant = c.base04;
        outline_variant = c.base03;
        hover = c.base02;
        on_hover = c.base05;

        terminal = {
          background = c.base00;
          foreground = c.base05;
          cursor = c.base05;
          cursor_text = c.base00;
          selection_bg = c.base02;
          selection_fg = c.base05;
          normal = {
            black = c.base00;
            red = c.base08;
            green = c.base0B;
            yellow = c.base0A;
            blue = c.base0D;
            magenta = c.base0E;
            cyan = c.base0C;
            white = c.base05;
          };
          bright = {
            black = c.base03;
            red = c.base08;
            green = c.base0B;
            yellow = c.base0A;
            blue = c.base0D;
            magenta = c.base0E;
            cyan = c.base0C;
            white = c.base07;
          };
        };
      };
    in
    {
      # Desligado para evitar que o alvo do Stylix injete chaves Format 1 (`mPrimary`)
      # na paleta Format 2 nativa do Noctalia v5.
      stylix.targets.noctalia.enable = false;

      programs.noctalia = {
        customPalettes.stylix = {
          version = 2;
          base = "Tokyo Night Moon";
          dark = mkVariant darkColors;
          light = mkVariant lightColors;
        };

        settings = {
          theme = {
            mode = "dark";
            shell_mode = "follow";
            source = "custom";
            custom_palette = "stylix";
            templates = {
              enable_builtin_templates = true;
              enable_community_templates = true;
              # Apps sem módulo no Stylix (e kitty, para alternância dinâmica de tema; o Stylix mantém fonte/opacidade).
              builtin_ids = [
                "kitty"
                "luciole"
              ]
              ++ lib.optional isUmbriel "umbriel";
              community_ids = [
                "antigravity"
                "fastfetch"
                "heroiclauncher"
                "pear-desktop"
                "prismlauncher"
                "steam"
                "telegram"
              ];
            };
          };

          wallpaper = {
            enabled = true;
            default.path = toString config.stylix.image;
            directory = "${config.home.homeDirectory}/Downloads/Fotos/Wallpaper";
            fill_mode = "crop";
            fill_color = "surface";
            transition = [
              "fade"
              "wipe"
              "disc"
            ];
            transition_duration = 1500;
            transition_on_startup = false;
            automation = {
              enabled = true;
              interval_seconds = 1800;
              order = "random";
              pause_on_fullscreen = true;
              recursive = true;
            };
          };

          # Backdrop é exclusivo do overview do Niri; ligado consome VRAM.
          backdrop = {
            enabled = isNiri;
            blur_intensity = 0.5;
            tint_intensity = 0.3;
          };
        };
      };
    };
}
