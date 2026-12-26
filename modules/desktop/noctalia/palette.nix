# Paleta clara customizada e tema, templates e wallpaper do Noctalia.
{ inputs, lib, ... }:
{
  flake.modules.homeManager.desktop-noctalia =
    { osConfig, config, ... }:
    let
      lightColors =
        (config.stylix.base16.mkSchemeAttrs ../assets/tokyo-night-moon-light.yaml).withHashtag;
      isUmbriel = osConfig.host.desktop == "umbriel";
      isHyprland = osConfig.host.desktop == "hyprland";
      isNiri = osConfig.host.desktop == "niri";
    in
    {
      programs.noctalia = {
        # Stylix gera só `.dark`; `.light` habilita `theme-mode-toggle`.
        customPalettes.stylix.light = with lightColors; {
          mPrimary = base0D;
          mOnPrimary = base00;
          mSecondary = base0E;
          mOnSecondary = base00;
          mTertiary = base0C;
          mOnTertiary = base00;
          mError = base08;
          mOnError = base00;
          mSurface = base00;
          mOnSurface = base05;
          mHover = base0C;
          mOnHover = base00;
          mSurfaceVariant = base01;
          mOnSurfaceVariant = base04;
          mOutline = base03;
          mShadow = base00;

          terminal = {
            foreground = base05;
            background = base00;
            cursor = base05;
            cursorText = base00;
            selectionFg = base05;
            selectionBg = base02;
            normal = {
              black = base00;
              red = base08;
              green = base0B;
              yellow = base0A;
              blue = base0D;
              magenta = base0E;
              cyan = base0C;
              white = base05;
            };
            bright = {
              black = base03;
              red = base08;
              green = base0B;
              yellow = base0A;
              blue = base0D;
              magenta = base0E;
              cyan = base0C;
              white = base07;
            };
          };
        };

        settings = {
          theme = {
            shell_mode = "follow";
            # Stylix só fornece a variante escura; o toggle não deve clarear o portal GNOME.
            sync_color_scheme = false;
            templates = {
              enable_builtin_templates = true;
              enable_community_templates = true;
              # Só apps sem módulo no Stylix; o resto fica no Stylix.
              builtin_ids = [ "luciole" ] ++ lib.optional isUmbriel "umbriel";
              community_ids = [
                "antigravity"
                "claude-code"
                "fastfetch"
                "heroiclauncher"
                "obsidian"
                "papirus-icons"
                "pear-desktop"
                "prismlauncher"
                "qbittorrent"
                "steam"
                "telegram"
                "thunderbird"
              ]
              ++ lib.optional isHyprland "hyprtoolkit";
              # `mango/apply.sh` usa hífen em vez de `source_optional`; renderizamos direto.
              user = lib.optionalAttrs (osConfig.host.desktop == "mango") {
                mango = {
                  input_path = "${inputs.noctalia}/assets/templates/mango/mango.conf";
                  output_path = "$XDG_CONFIG_HOME/mango/noctalia.conf";
                  post_hook = "mmsg dispatch reload_config 2>/dev/null || true";
                };
              };
            };
          };

          wallpaper = {
            enabled = true;
            directory = "${config.home.homeDirectory}/Downloads/Fotos/Wallpaper";
            fill_mode = "fit";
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
      stylix.targets.noctalia.enable = true;
    };
}
