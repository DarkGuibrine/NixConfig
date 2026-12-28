# Mensageria/e-mail e Nixcord (Discord Phoenix + Sunbird) da feature `homeManager.desktop`.
{ inputs, ... }:
{
  flake.modules.homeManager.desktop =
    { config, pkgs, ... }:
    let
      # O patch do Nixcord falha com --fuzz=0 no Sunbird 0.8.8; o hunk de
      # `ui-desktop/src/lib.rs` só mudou de contexto.
      sunbird = (pkgs.callPackage "${inputs.nixcord}/pkgs/sunbird" { }).overrideAttrs {
        patchFlags = [
          "-p1"
          "--fuzz=1"
        ];
      };
      c = config.lib.stylix.colors.withHashtag;
      stylixSunbirdTheme = pkgs.writeText "stylix.theme.css" ''
        /**
         * @name Stylix
         * @description Paleta Base16 gerada pelo Stylix
         * @mode ${config.stylix.polarity}
         */
        :root {
          --bg-secondary: ${c.base00};
          --bg-primary: ${c.base01};
          --bg-elevated: ${c.base02};
          --accent-color: ${c.base0D};
          --text-normal: ${c.base05};
          --text-muted: ${c.base04};
          --ui-border-color: ${c.base03};
        }
      '';
    in
    {
      imports = [ inputs.nixcord.homeModules.nixcord ];

      home.packages = with pkgs; [
        protonmail-desktop
        telegram-desktop
      ];

      # O alvo `nixcord` do Stylix ainda lê opções legadas (Electron),
      # removidas no refactor de clientes opt-in do Nixcord.
      stylix.targets.nixcord.enable = false;

      programs.nixcord = {
        enable = true;
        discord.phoenix = {
          enable = true;
          clientMod = "sunbird";
          sunbird = {
            package = sunbird;
            themes.stylix = stylixSunbirdTheme;
          };
        };
        config.plugins.sunbird = {
          desktop-themes = {
            enable = true;
            theme = "file:stylix.theme.css";
          };
          call-timer.enable = true;
          silent-typing.enable = true;
          clear-urls.enable = true;
          translate = {
            enable = true;
            target = "pt";
          };
          fix-embeds = {
            enable = true;
            customInstagramDomain = "www.oginstagram.com";
            customRules = "reddit.com=rxddit.com";
          };
          text-replace.enable = true;
          view-raw.enable = true;
          no-reply-mention.enable = true;
          read-all.enable = true;
          hide-composer-buttons.enable = true;
          member-count.enable = true;
          taptap.enable = true;
          message-logger = {
            enable = true;
            keepAcrossRestarts = true;
          };
          permissions-viewer.enable = true;
          platform-indicators.enable = true;
          relationship-notifier.enable = true;
          reviewdb.enable = true;
          server-details.enable = true;
          copy-user-urls.enable = true;
          game-activity-toggle.enable = true;
          no-ads.enable = true;
          no-telemetry.enable = true;
          pin-dms.enable = true;
          reverse-image-search.enable = true;
          server-list-indicators.enable = true;
          unsuppress-embeds.enable = true;

          collapse-channels.enable = true;
          fakenitro.enable = true;
          silent-message-toggle.enable = true;
          always-expand-roles.enable = true;
          gif-provider-switcher.enable = true;
        };
      };
    };
}
