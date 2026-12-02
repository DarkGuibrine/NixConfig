# Paleta clara customizada e tema, templates e wallpaper do Noctalia.
{ lib, ... }:
{
  home.desktop-noctalia =
    {
      config,
      hostDesktop,
      inputs,
      ...
    }:
    let
      lightColors =
        (config.stylix.base16.mkSchemeAttrs ../assets/tokyo-night-moon-light.yaml).withHashtag;
      isUmbriel = hostDesktop == "umbriel";
      isHyprland = hostDesktop == "hyprland";
      isNiri = hostDesktop == "niri";
    in
    {
      programs.noctalia = {
        # O módulo `stylix.targets.noctalia` gera apenas a variante `.dark`;
        # definimos `.light` para que `noctalia msg theme-mode-toggle` alterne de verdade.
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
            # `builtin` não é usado: o alvo Stylix fixa `source = "custom"` +
            # `custom_palette = "stylix"` (ver `stylix.targets.noctalia`).
            templates = {
              enable_builtin_templates = true;
              enable_community_templates = true;
              # Preferência estrita ao Stylix: tudo que possui módulo no Stylix fica no Stylix;
              # aqui entram apenas os apps instalados exclusivos do Noctalia.
              builtin_ids = [ "luciole" ] ++ lib.optional isUmbriel "umbriel";
              community_ids = [
                "antigravity"
                "fastfetch"
                "heroiclauncher"
                "papirus-icons"
                "pear-desktop"
                "prismlauncher"
                "steam"
                "telegram"
                "thunderbird"
              ]
              ++ lib.optional isHyprland "hyprtoolkit";
              # `mango/apply.sh` upstream procura `source(-optional)?` com hífen em vez de
              # `source_optional` (underscore) e falha ao tentar `>>` no symlink somente-leitura
              # do Home Manager; renderizamos o template oficial direto via `templates.user`.
              user = lib.optionalAttrs (hostDesktop == "mango") {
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

          # O layer-shell `noctalia-backdrop` é exclusivo do overview do Niri;
          # desativá-lo nos demais compositors poupa VRAM e texturas em repouso
          # (superfícies e wallpaper ficam residentes na GPU enquanto ativo).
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
