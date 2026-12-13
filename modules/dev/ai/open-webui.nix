# Interface web para o llama.cpp local com autenticação ativa e busca via SearXNG no omega.
let
  models = import ./_models.nix;
in
{ config, ... }:
let
  inherit (config) inventory;
in
{
  flake.modules.nixos.open-webui = {
    systemd = {
      tmpfiles.rules = [ "d /var/lib/open-webui 0750 root root -" ];
      services.docker-open-webui.after = [ "llama-cpp.service" ];
    };

    virtualisation.oci-containers = {
      backend = "docker";
      containers.open-webui = {
        image = "ghcr.io/open-webui/open-webui:v0.13.4";
        autoStart = true;
        extraOptions = [
          "--network=host"
          "--cap-drop=ALL"
          "--security-opt=no-new-privileges:true"
        ];
        environment = {
          HOST = "127.0.0.1";
          PORT = "3080";
          OPENAI_API_BASE_URL = models.apiBaseUrl;
          OPENAI_API_KEY = "llama-cpp-local";
          ENABLE_OLLAMA_API = "false";
          ENABLE_RAG_WEB_SEARCH = "true";
          RAG_WEB_SEARCH_ENGINE = "searxng";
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
