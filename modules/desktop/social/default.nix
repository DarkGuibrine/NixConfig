# Esqueleto da feature `home.desktop-social`: pacotes de mensageria/e-mail e
# configuração base do Nixcord (Discord Phoenix + Sunbird).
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

      # O alvo `nixcord` do Stylix ainda lê opções legadas (Electron),
      # removidas no refactor de clientes opt-in do Nixcord.
      stylix.targets.nixcord.enable = false;

      programs.nixcord = {
        enable = true;
        discord.phoenix = {
          enable = true;
          clientMod = "sunbird";
        };
      };
    };
}
