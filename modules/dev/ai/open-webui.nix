# Interface web para o llama.cpp local com autenticação ativa e busca via SearXNG no omega.
{ config, ... }:
let
  inherit (config) inventory;
in
{
  flake.modules.nixos.open-webui = { pkgs, ... }: {
    # Permite que o container (bridge docker0) alcance o llama-cpp-netbird.socket sem --network=host.
    networking.firewall.interfaces.docker0.allowedTCPPorts = [ 11434 ];

    systemd = {
      tmpfiles.rules = [ "d /var/lib/open-webui 0750 root root -" ];

      services.docker-open-webui = {
        after = [
          "llama-cpp.service"
          "netbird.service"
        ];
        unitConfig.OnFailure = "backup-failure-notify@%n.service";
      };

      services.docker-update-open-webui = {
        description = "Atualiza a imagem latest do Open-WebUI e recria o container";
        after = [
          "docker.service"
          "docker.socket"
        ];
        requires = [ "docker.service" ];
        unitConfig.OnFailure = "backup-failure-notify@%n.service";
        path = [
          pkgs.docker
          pkgs.systemd
          pkgs.coreutils
        ];
        serviceConfig.Type = "oneshot";
        script = ''
          set -eu
          image="ghcr.io/open-webui/open-webui:latest"
          before=$(docker image inspect --format '{{.Id}}' "$image" 2>/dev/null || true)
          docker pull --quiet "$image" >/dev/null
          after=$(docker image inspect --format '{{.Id}}' "$image")
          if [ "$before" != "$after" ]; then
            systemctl restart docker-open-webui.service
          fi
        '';
      };

      timers.docker-update-open-webui = {
        description = "Verificação diária de nova imagem do Open-WebUI";
        wantedBy = [ "timers.target" ];
        timerConfig = {
          OnCalendar = "04:00";
          Persistent = true;
          RandomizedDelaySec = "15m";
        };
      };
    };

    virtualisation.oci-containers = {
      backend = "docker";
      containers.open-webui = {
        image = "ghcr.io/open-webui/open-webui:latest";
        autoStart = true;
        ports = [ "127.0.0.1:3080:8080" ];
        extraOptions = [
          "--cap-drop=ALL"
          "--security-opt=no-new-privileges:true"
        ];
        environment = {
          HOST = "0.0.0.0";
          PORT = "8080";
          OPENAI_API_BASE_URL = "http://${inventory.netbirdIps.alfa}:11434/v1";
          OPENAI_API_KEY = "llama-cpp-local";
          ENABLE_OLLAMA_API = "false";
          ENABLE_WEB_SEARCH = "true";
          WEB_SEARCH_ENGINE = "searxng";
          SEARXNG_QUERY_URL = "https://searxng.${inventory.domain}/search?q=<query>&format=json";
          WEBUI_AUTH = "true";
        };
        volumes = [
          "/var/lib/open-webui:/app/backend/data"
        ];
      };
    };
  };
}
