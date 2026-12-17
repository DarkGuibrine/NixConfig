# Esqueleto da feature `home.desktop-social`: pacotes de mensageria/e-mail,
# configuração base do Discord Phoenix com Equicord e preferências globais.
# A lista de plugins vive em `./plugins.nix`.
{ inputs, ... }:
{
  flake.modules.homeManager.desktop-social =
    { config, pkgs, ... }:
    let
      colors = config.lib.stylix.colors;
      stylixTheme = ''
        /**
         * @name Stylix
         * @author Stylix
         * @version 1.0.0
         * @description Tema gerado pelo Stylix.
         */
        :root {
          --background-primary: #${colors.base00};
          --background-secondary: #${colors.base01};
          --background-secondary-alt: #${colors.base01};
          --background-tertiary: #${colors.base00};
          --background-floating: #${colors.base02};
          --background-surface-high: #${colors.base02};
          --background-surface-higher: #${colors.base02};
          --background-base-lowest: #${colors.base00};
          --background-base-lower: #${colors.base00};
          --background-base-low: #${colors.base01};
          --bg-base-secondary: #${colors.base01};
          --bg-base-tertiary: #${colors.base00};
          --bg-overlay-chat: #${colors.base00};
          --background-modifier-accent: #${colors.base02};
          --background-mod-subtle: #${colors.base02};
          --card-primary-bg: #${colors.base02};
          --modal-background: #${colors.base01};
          --border-subtle: #${colors.base02};
          --border-normal: #${colors.base02};
          --border-faint: #${colors.base02};
          --border-strong: #${colors.base03};
          --brand-500: #${colors.base0D};
          --brand-experiment: #${colors.base0D};
          --accent-color: #${colors.base0D};
          --control-brand-foreground: #${colors.base0D};
          --text-strong: #${colors.base07};
          --text-normal: #${colors.base05};
          --text-primary: #${colors.base05};
          --text-default: #${colors.base05};
          --interactive-active: #${colors.base05};
          --text-muted: #${colors.base04};
          --channels-default: #${colors.base04};
          --header-secondary: #${colors.base04};
          --interactive-muted: #${colors.base03};
          --font-primary: "${config.stylix.fonts.sansSerif.name}";
          --font-code: "${config.stylix.fonts.monospace.name}";
        }
      '';
    in
    {
      imports = [ inputs.nixcord.homeModules.nixcord ];

      home.packages = with pkgs; [
        protonmail-desktop
        telegram-desktop
        thunderbird
      ];

      # O alvo `nixcord` do Stylix ainda lê opções antigas do Nixcord
      # (Electron), que não existem no Phoenix; o tema do Phoenix é gerado abaixo.
      stylix.targets.nixcord.enable = false;

      xdg.dataFile."equicord/themes/stylix.theme.css".text = stylixTheme;

      programs.nixcord = {
        enable = true;

        discord.phoenix = {
          enable = true;
          clientMod = "equicord";
          equicord.settings = {
            enabledThemes = [ "stylix.theme.css" ];
            # Binário selado pelo Nix: não buscar atualizações no upstream.
            autoUpdate = false;
            autoUpdateNotification = true;
            useQuickCss = true;

            "notifications.timeout" = 5000;
            "notifications.position" = "bottom-right";
            "notifications.useNative" = "not-focused";
            "notifications.missed" = true;
            "notifications.logLimit" = 50;

            "cloud.authenticated" = true;
            "cloud.url" = "https://cloud.equicord.org/";
            "cloud.settingsSync" = false;
          };
        };
      };
    };
}
