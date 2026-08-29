{
  config,
  lib,
  pkgs,
  ...
}:
let
  proxyAddr = "127.0.0.1";
  ollamaPort = 11434;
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
      "qwen3.5:9b"
      "gemma3:4b"
    ];
    syncModels = true;
    user = "ollama";
    group = "agents";
    environmentVariables = {
      OLLAMA_FLASH_ATTENTION = "1";
      OLLAMA_KV_CACHE_TYPE = "q8_0";
      OLLAMA_NUM_CTX = "32768";
      OLLAMA_NUM_PARALLEL = "1";
      OLLAMA_MAX_LOADED_MODELS = "1";
      OLLAMA_KEEP_ALIVE = "5m";
    };
  };

  # interface web do Ollama em http://localhost:8080
  services.open-webui = {
    enable = true;
    host = "0.0.0.0";
    port = 8080;
    environment = {
      OLLAMA_BASE_URL = "http://127.0.0.1:11434";
    };
  };

  # Modelfiles com limite de saída maior (num_predict) que o default (~2048)
  environment.etc = {
    "ollama-models/qwen.Modelfile".text = ''
      FROM qwen3.5:9b
      PARAMETER num_predict -1
    '';
    "ollama-models/gemma.Modelfile".text = ''
      FROM gemma3:4b
      PARAMETER num_predict -1
    '';
  };

  systemd.services.ollama-custom-models = {
    description = "Cria modelos Ollama com limite de output maior";
    wantedBy = [ "multi-user.target" ];
    requires = [ "ollama-model-loader.service" ];
    after = [ "ollama-model-loader.service" ];
    serviceConfig = {
      Type = "oneshot";
      User = "ollama";
      RemainAfterExit = true;
    };
    script = ''
      ${pkgs.ollama}/bin/ollama create qwen3.5-9b -f /etc/ollama-models/qwen.Modelfile || true
      ${pkgs.ollama}/bin/ollama create gemma3-4b -f /etc/ollama-models/gemma.Modelfile || true
    '';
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

  users.groups.agents = { };

  # garante acesso ao /dev/dri (renderD128) da Arc para o backend Vulkan
  users.users.ollama.extraGroups = [
    "video"
    "render"
    "agents"
  ];
}
