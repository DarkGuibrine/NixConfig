ws{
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
    ollama-cuda
  ];

  services.ollama = {
    enable = true;
    host = proxyAddr;
    port = ollamaPort;
    package = pkgs.ollama-cuda.override {
      cudaArches = [
        "sm_61"
        "sm_75"
        "sm_80"
        "sm_86"
        "sm_89"
        "sm_90"
        "sm_100"
        "sm_103"
        "sm_120"
        "sm_121"
      ];
    };
    loadModels = [ "qwen3.5:4b" ];
    syncModels = true;
    user = "ollama";
    group = "agents";
    environmentVariables = {
      OLLAMA_KV_CACHE_TYPE = "q8_0";
      OLLAMA_FLASH_ATTENTION = "0";
      OLLAMA_NUM_CTX = "8192";
      OLLAMA_GPU_OVERHEAD = "512";
      OLLAMA_NUM_PARALLEL = "1";
      OLLAMA_MAX_LOADED_MODELS = "1";
    };
  };

  systemd.services.ollama = {
    serviceConfig = {
      DynamicUser = lib.mkForce false;
      PrivateUsers = lib.mkForce false;
      RestrictNamespaces = lib.mkForce false;
    };
  };

  systemd.services.ollama-model-loader.wantedBy = lib.mkForce [ ];

  services.nextjs-ollama-llm-ui = {
    enable = true;
    hostname = proxyAddr;
    port = nextjsOllamaPort;
    ollamaUrl = "http://${v4}:${toString ollamaPort}";
  };

  users.groups.agents = { };
}
