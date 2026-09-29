# Home Assistant nativo (substitui o container privileged com network_mode host).
#
# `config = null` (default do módulo) é o ponto importante: com ele o Nix NÃO
# gerencia o configuration.yaml, apenas aponta o configDir para /var/lib/hass.
# Então a migração é copiar o diretório do container e pronto — o YAML continua
# sendo editado pela interface do Home Assistant.
#
#GANHO DE SEGURANÇA: o container rodava `privileged: true` + rede do host.
# O serviço nativo roda como usuário do systemd com um capote bem mais fechado.
# Se alguma integração reclamar (Bluetooth, USB, addons), esse é o ponto a
# revisar — o serviço está desligado por padrão justamente por causa disso.
{
  lib,
  config,
  ...
}:

let
  inherit (lib) mkIf;
  cfg = config.selfHost;
in
{
  config.hosts.omega.nixos = mkIf cfg.enable.homeAssistant {
    services.home-assistant = {
      enable = true;

      # Onde o configuration.yaml e o .storage vão ficar.
      configDir = "/var/lib/hass";

      # managed by Nix: sem isso o módulo sobrescreve o YAML a cada boot.
      config = null;

      # Recursos extras que o container "privileged" dava de graça.
      extraPackages = with config.pkgs; [
        ffmpeg
        python3Packages.aiohttp
        sqlite
      ];
    };

    systemd.tmpfiles.rules = [ "d /var/lib/hass 0755 home-assistant home-assistant - -" ];
  };
}
