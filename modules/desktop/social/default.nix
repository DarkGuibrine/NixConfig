# Esqueleto da feature `home.desktop-social`: pacotes de mensageria/e-mail e
# configuração base do Nixcord (Discord Phoenix + Sunbird).
# A lista de plugins vive em `./plugins.nix`.
{ inputs, ... }:
{
  flake.modules.homeManager.desktop-social =
    { pkgs, ... }:
    let
      # O patch do Nixcord falha com --fuzz=0 no Sunbird 0.8.8; o hunk de
      # `ui-desktop/src/lib.rs` só mudou de contexto.
      sunbird = (pkgs.callPackage "${inputs.nixcord}/pkgs/sunbird" { }).overrideAttrs {
        patchFlags = [
          "-p1"
          "--fuzz=1"
        ];
      };
    in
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
          sunbird.package = sunbird;
        };
      };
    };
}
