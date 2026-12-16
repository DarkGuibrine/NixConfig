# Esqueleto da feature `home.desktop-social`: pacotes de mensageria/e-mail,
# configuração base do Discord Phoenix com Equicord e preferências globais.
# A lista de plugins vive em `./plugins.nix`.
{ inputs, ... }:
{
  flake.modules.homeManager.desktop-social =
    { pkgs, ... }:
    {
      imports = [ inputs.nixcord.homeModules.nixcord ];

      home.packages = with pkgs; [
        protonmail-desktop
        telegram-desktop
        thunderbird
      ];

      # O alvo `nixcord` do Stylix ainda lê opções antigas do Nixcord, removidas
      # no refactor de clientes opt-in. Phoenix não usa CSS do Stylix.
      stylix.targets.nixcord.enable = false;

      programs.nixcord = {
        enable = true;

        discord.phoenix = {
          enable = true;
          clientMod = "equicord";
          equicord.settings = {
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
