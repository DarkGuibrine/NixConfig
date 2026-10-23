{ ... }:
{
  hosts.Alfa.nixos =
    { config, lib, pkgs, ... }:
    let
      cfg = config.services.llama-cpp;
      proxyAddr = "127.0.0.1";
      serverPort = 8080;
      webuiPort = 3000;

      # Parâmetros de sampling iguais aos Modelfiles do ollama (coding)
      codingParams = {
        temp = "0.1";
        top-p = "0.95";
        top-k = "40";
        repeat-penalty = "1.1";
      };

      # Equivalentes GGUF dos modelos que eram gerados via Modelfile no ollama
      modelsPreset = {
        "qwen2.5-coder-3b" = {
          hf-repo = "Qwen/Qwen2.5-Coder-3B-Instruct-GGUF";
          hf-file = "qwen2.5-coder-3b-instruct-q4_k_m.gguf";
          alias = "qwen2.5-coder:3b";
        }
        // codingParams;
        "qwen2.5-coder-1.5b" = {
          hf-repo = "Qwen/Qwen2.5-Coder-1.5B-Instruct-GGUF";
          hf-file = "qwen2.5-coder-1.5b-instruct-q4_k_m.gguf";
          alias = "qwen2.5-coder:1.5b";
        }
        // codingParams;
        "deepseek-coder-1.3b" = {
          hf-repo = "TheBloke/deepseek-coder-1.3b-instruct-GGUF";
          hf-file = "deepseek-coder-1.3b-instruct.Q4_K_M.gguf";
          alias = "deepseek-coder:1.3b";
        }
        // codingParams;
        "granite-code-3b" = {
          hf-repo = "CastawayEGR/granite-3b-code-base-gguf";
          hf-file = "granite-3b-code-base.Q4_K_M.gguf";
          alias = "granite-code:3b";
        }
        // codingParams;
        d1-omni-600M = {
          hf-repo = "LiquidAI/d1-omni-600M-GGUF";
          hf-file = "d1-omni-600M-Q8_0.gguf";
          alias = "d1-omni-600M";
          temp = "0.6";
          top-p = "0.95";
        };
        "qwen2.5-3b" = {
          hf-repo = "Qwen/Qwen2.5-3B-Instruct-GGUF";
          hf-file = "qwen2.5-3b-instruct-q4_k_m.gguf";
          alias = "qwen2.5:3b";
          temp = "0.7";
          top-p = "0.95";
          top-k = "40";
          repeat-penalty = "1.1";
        };
      };

      presetFile = pkgs.writeText "models-preset.ini" ''
        ${lib.concatStringsSep "\n" (
          lib.mapAttrsToList (
            name: params:
            "[${name}]\n${lib.concatStringsSep "\n" (
              lib.mapAttrsToList (k: v: "${k} = ${v}") params
            )}\n"
          ) modelsPreset
        )}
      '';
    in
    {
      environment.systemPackages = with pkgs; [
        llama-cpp-vulkan
      ];

      services.llama-cpp = {
        enable = true;
        package = pkgs.llama-cpp-vulkan;

        settings = {
          host = proxyAddr;
          port = serverPort;

          # multi-modelo via preset; o llama.cpp baixa do HF sob demanda
          models-preset = presetFile;

          # --- GPU: Intel Arc B570 (10 GB VRAM) via Vulkan ---
          # --fit (default "on") ajusta gpu-layers/ctx pra caber na VRAM
          fit-target = "8500";      # ~1.5 GB de folga pro compositor Wayland
          gpu-layers = "999";       # offload total (o --fit reduz se faltar)
          split-mode = "none";      # GPU única: sem split de camadas
          main-gpu = "0";

          # --- Contexto / paralelismo ---
          ctx-size = 32768;          # o dobro do ollama; cabe folgado em 10 GB
          parallel = 2;              # 2 slots (era OLLAMA_NUM_PARALLEL=2)
          kv-unified-per-slot = 16384; # KV unificado, 16k por slot

          # --- Cache ---
          cache-type-k = "q8_0";     # KV quantizado (OLLAMA_KV_CACHE_TYPE=q8_0)
          cache-type-v = "q8_0";
          flash-attn = "on";         # FA é o maior ganho em Vulkan
          cache-reuse = "256";       # reuso de prefixo: ganho grande em coding

          # --- Memória / carga ---
          models-max = "1";          # 1 modelo na VRAM por vez
          sleep-idle-seconds = 600;  # mantém carregado 10min (OLLAMA_KEEP_ALIVE)
        };
      };

      # Web UI própria do llama.cpp em :8080 (root da API em /v1)
      services.open-webui = {
        enable = false;
        host = proxyAddr;
        port = webuiPort;
        environment = {
          OPENAI_API_BASE_URL = "http://${proxyAddr}:${toString serverPort}/v1";
          OPENAI_API_KEY = "sk-llamacpp";
          ANONYMIZED_TELEMETRY = "false";
        };
      };

      # Acesso ao device Vulkan/DRM para Intel Arc
      systemd.services.llama-cpp = {
        serviceConfig = {
          DynamicUser = lib.mkForce false;
          User = "llama-cpp";
          Group = "agents";
          PrivateUsers = lib.mkForce false;
          PrivateDevices = lib.mkForce false;
          DeviceAllow = [ "/dev/dri rw" ];
          # Limites de recursos
          MemoryMax = "12G";
          MemorySwapMax = "4G";
          # Reinício inteligente
          Restart = lib.mkForce "on-failure";
          RestartSec = lib.mkForce "10s";
          StartLimitIntervalSec = "5min";
          StartLimitBurst = 3;
        };
        environment = {
          # workaround nixpkgs#441531: cache de shader Vulkan
          XDG_CACHE_HOME = "/var/cache/llama-cpp";
          MESA_SHADER_CACHE_DIR = "/var/cache/llama-cpp";
          # onde o llama-server guarda os GGUFs baixados do HuggingFace
          LLAMA_CACHE = "/var/cache/llama-cpp";
        };
      };

      systemd.tmpfiles.rules = [
        "d /var/cache/llama-cpp 0750 llama-cpp agents -"
        "d /var/lib/llama-cpp 0750 llama-cpp agents -"
      ];

      users.groups.agents = { };

      users.groups.llama-cpp = { };

      users.users.llama-cpp = {
        isSystemUser = true;
        group = "llama-cpp";
        extraGroups = [ "video" "render" "agents" ];
        home = "/var/lib/llama-cpp";
        createHome = true;
      };
    };
}
