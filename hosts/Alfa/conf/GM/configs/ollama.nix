{
  config,
  lib,
  pkgs,
  ...
}:
let
  proxyAddr = "127.0.0.1";
  ollamaPort = 11434;
  nextjsOllamaPort = 3000;
  v4 = proxyAddr;
in
{
  environment.systemPackages = with pkgs; [
    ollama
  ];

  services.ollama = {
    enable = true;
    host = proxyAddr;
    port = ollamaPort;
    package = pkgs.ollama-vulkan;
    loadModels = [
      "qwen3:8b"
      "gemma3:4b"
    ];
    syncModels = true;
    user = "ollama";
    group = "agents";
    environmentVariables = {
      OLLAMA_FLASH_ATTENTION = "1";
      OLLAMA_KV_CACHE_TYPE = "q8_0";
      OLLAMA_NUM_CTX = "16384";
      OLLAMA_NUM_PARALLEL = "1";
      OLLAMA_MAX_LOADED_MODELS = "2";
      OLLAMA_KEEP_ALIVE = "5m";
    };
  };

  # interface web do Ollama em http://localhost:8080
  services.open-webui = {
    enable = true;
    environment = {
      OLLAMA_BASE_URL = "http://127.0.0.1:11434";
    };
  };

  systemd.services.ollama = {
    serviceConfig = {
      DynamicUser = lib.mkForce false;
      PrivateUsers = lib.mkForce false;
      RestrictNamespaces = lib.mkForce false;
    };
  };

  systemd.tmpfiles.rules = [
    "d /var/lib/ollama/models 0750 ollama agents -"
  ];

  systemd.services.ollama-model-loader.wantedBy = lib.mkForce [ ];

  users.groups.agents = { };

  # garante acesso ao /dev/dri (renderD128) da Arc para o backend Vulkan
  users.users.ollama.extraGroups = [
    "video"
    "render"
    "agents"
  ];
}
