{
  nixos.alfa =
    {
      inventory,
      lib,
      pkgs,
      ...
    }:
    let
      proxyAddr = "127.0.0.1";
      serverPort = 8080;

      # Parâmetros de sampling e decoding especulativo para coding
      codingParams = {
        temp = "0.1";
        top-p = "0.95";
        top-k = "40";
        repeat-penalty = "1.1";
        # Draftless n-gram speculative decoding: acelera refatoração/edição sem gastar VRAM extra
        spec-type = "ngram-mod";
      };

      # Equivalentes GGUF baixados sob demanda do HuggingFace pelo router do llama-server
      modelsPreset = {
        # --- Uso Geral, Agentes & Visão (100% VRAM) ---
        "qwen3.5-9b" = {
          hf-repo = "unsloth/Qwen3.5-9B-GGUF:Q4_K_M";
          alias = "qwen3.5:9b";
          temp = "0.6";
          top-p = "0.95";
          top-k = "20";
          repeat-penalty = "1.05";
        };
        "qwen3-14b" = {
          hf-repo = "bartowski/Qwen_Qwen3-14B-GGUF:IQ4_XS";
          alias = "qwen3:14b";
          ctx-size = "16384";
          temp = "0.6";
          top-p = "0.95";
          top-k = "20";
          repeat-penalty = "1.1";
        };
        "qwen3-8b" = {
          hf-repo = "Qwen/Qwen3-8B-GGUF";
          hf-file = "Qwen3-8B-Q4_K_M.gguf";
          alias = "qwen3:8b";
          temp = "0.6";
          top-p = "0.95";
          top-k = "20";
          repeat-penalty = "1.1";
        };
        "qwen3.5-4b" = {
          hf-repo = "unsloth/Qwen3.5-4B-GGUF:Q4_K_M";
          alias = "qwen3.5:4b";
          temp = "0.6";
          top-p = "0.95";
          top-k = "20";
          repeat-penalty = "1.05";
        };

        # --- Coding & Arquitetura ---
        # MoE híbrido (30.5B totais / 3.3B ativos por token): atenção na VRAM + experts na RAM DDR4
        "qwen3-coder-30b-a3b" = {
          hf-repo = "ggml-org/Qwen3-Coder-30B-A3B-Instruct-GGUF:Q4_K_M";
          alias = "qwen3-coder:30b-a3b";
        }
        // codingParams;
        "qwen2.5-coder-14b" = {
          hf-repo = "bartowski/Qwen2.5-Coder-14B-Instruct-GGUF";
          hf-file = "Qwen2.5-Coder-14B-Instruct-IQ4_XS.gguf";
          alias = "qwen2.5-coder:14b";
        }
        // codingParams;
        "qwen2.5-coder-7b" = {
          hf-repo = "Qwen/Qwen2.5-Coder-7B-Instruct-GGUF";
          hf-file = "qwen2.5-coder-7b-instruct-q4_k_m.gguf";
          alias = "qwen2.5-coder:7b";
        }
        // codingParams;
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

        # --- Raciocínio Profundo (Chain-of-Thought) ---
        "deepseek-r1-8b" = {
          hf-repo = "bartowski/deepseek-ai_DeepSeek-R1-0528-Qwen3-8B-GGUF:Q4_K_M";
          alias = "deepseek-r1:8b";
          temp = "0.6";
          top-p = "0.95";
          top-k = "20";
        };

        # --- Multimodal (Visão/OCR) & Escrita PT-BR ---
        "gemma4-12b" = {
          hf-repo = "ggml-org/gemma-4-12B-it-GGUF:Q4_K_M";
          alias = "gemma4:12b";
          ctx-size = "16384";
          temp = "1.0";
          top-p = "0.95";
          top-k = "64";
        };
        "gemma4-e4b" = {
          hf-repo = "ggml-org/gemma-4-E4B-it-GGUF:Q4_K_M";
          alias = "gemma4:e4b";
          temp = "1.0";
          top-p = "0.95";
          top-k = "64";
        };

        # --- Embeddings & RAG Semântico ---
        "qwen3-embedding-0.6b" = {
          hf-repo = "Qwen/Qwen3-Embedding-0.6B-GGUF:Q8_0";
          alias = "qwen3-embedding:0.6b";
          embeddings = "true";
          ctx-size = "8192";
        };
      };

      presetFile = pkgs.writeText "models-preset.ini" ''
        version = 1

        ${lib.concatStringsSep "\n" (
          lib.mapAttrsToList (
            name: params:
            "[${name}]\n${
              lib.concatStringsSep "\n" (lib.mapAttrsToList (k: v: "${k} = ${toString v}") params)
            }\n"
          ) modelsPreset
        )}
      '';
    in
    {
      environment = {
        systemPackages = with pkgs; [
          llama-cpp-vulkan
        ];
        variables = {
          # Compartilha o mesmo diretório de GGUFs entre o serviço e o CLI do usuário `gui`
          LLAMA_CACHE = "/var/lib/llama-cpp/models";
        };
      };

      services.llama-cpp = {
        enable = true;
        package = pkgs.llama-cpp-vulkan;

        settings = {
          host = proxyAddr;
          port = serverPort;

          # Multi-modelo via preset; o llama.cpp baixa do HF sob demanda
          models-preset = presetFile;

          # --- GPU: Intel Arc B570 (10 GB GDDR6 @ 380 GB/s) via Vulkan ---
          # `fit-target` define a margem livre (headroom) reservada na GPU (~1.25 GB para o Wayland),
          # deixando ~8.75 GB utilizáveis; não fixar `gpu-layers` para permitir auto-offload MoE/parcial.
          fit = "on";
          fit-target = 1280;
          fit-ctx = 8192;
          split-mode = "none";
          main-gpu = 0;

          # --- CPU & Batch (Ryzen 5 5500: 6C/12T + 144 motores XMX SIMD32 da Arc B570) ---
          threads = 6; # núcleos físicos para decode/offload híbrido sem contenção de SMT
          threads-batch = 12; # threads totais para prompt processing paralelo
          batch-size = 4096;
          ubatch-size = 2048; # satura as unidades matriciais XMX Xe2 da Battlemage em prompts longos de código

          # --- Contexto / paralelismo (KV Cache unificado compartilhado entre os 2 slots) ---
          ctx-size = 32768;
          parallel = 2;
          kv-unified = true;
          kv-unified-per-slot = 32768;

          # --- Cache & Templates / Reasoning ---
          cache-type-k = "q8_0";
          cache-type-v = "q8_0";
          flash-attn = "on";
          cache-reuse = 256;
          jinja = true;
          reasoning-format = "deepseek";

          # --- Memória / carga ---
          models-max = 1;
          sleep-idle-seconds = 600;
        };
      };

      # Acesso real ao device Vulkan/DRM para Intel Arc (ANV) no sandbox do systemd
      systemd = {
        sockets.llama-cpp-netbird = {
          description = "Socket proxy do llama.cpp na malha NetBird";
          wantedBy = [ "sockets.target" ];
          listenStreams = [ "${inventory.netbirdIps.alfa}:11434" ];
          socketConfig.FreeBind = true;
        };

        services = {
          llama-cpp-netbird = {
            description = "Proxy de conexões NetBird para o llama.cpp local";
            requires = [ "llama-cpp-netbird.socket" ];
            after = [
              "llama-cpp-netbird.socket"
              "llama-cpp.service"
            ];
            serviceConfig = {
              ExecStart = "${pkgs.systemd}/lib/systemd/systemd-socket-proxyd 127.0.0.1:8080";
              DynamicUser = true;
              PrivateTmp = true;
            };
          };

          llama-cpp = {
            unitConfig = {
              StartLimitIntervalSec = "5min";
              StartLimitBurst = 3;
              OnFailure = "backup-failure-notify@%n.service";
            };
            serviceConfig = {
              DynamicUser = lib.mkForce false;
              User = "llama-cpp";
              Group = "agents";
              SupplementaryGroups = [
                "render"
                "video"
              ];
              PrivateUsers = lib.mkForce false;
              PrivateDevices = lib.mkForce false;
              # `char-drm rw` libera /dev/dri/renderD128 e /dev/dri/card* (passar o
              # diretório `/dev/dri` em DeviceAllow bloqueava os char devices no cgroup!)
              DeviceAllow = lib.mkForce [ "char-drm rw" ];
              # Mesa ANV lê /proc/cpuinfo e /proc/meminfo para inicializar o device Vulkan
              ProcSubset = lib.mkForce "all";
              ProtectProc = lib.mkForce "default";
              MemoryDenyWriteExecute = lib.mkForce false;

              # Remove `LLAMA_CACHE` padrão do módulo upstream para evitar definição duplicada
              Environment = lib.mkForce [ ];

              MemoryHigh = "18G";
              MemoryMax = "22G";
              MemorySwapMax = "4G";

              Restart = lib.mkForce "on-failure";
              RestartSec = lib.mkForce "10s";
            };
            environment = {
              # Carrega direto o ICD Vulkan da Intel (ANV), evitando erros de Turnip/Asahi/etc.
              VK_DRIVER_FILES = "/run/opengl-driver/share/vulkan/icd.d/intel_icd.x86_64.json";
              XDG_CACHE_HOME = "/var/cache/llama-cpp";
              MESA_SHADER_CACHE_DIR = "/var/cache/llama-cpp/mesa";
              LLAMA_CACHE = "/var/lib/llama-cpp/models";
            };
          };
        };

        tmpfiles.rules = [
          "d /var/cache/llama-cpp 0750 llama-cpp agents -"
          "d /var/cache/llama-cpp/mesa 0750 llama-cpp agents -"
          "d /var/lib/llama-cpp 0750 llama-cpp agents -"
          "d /var/lib/llama-cpp/models 0750 llama-cpp agents -"
          "d /var/lib/open-webui 0750 root root -"
        ];
      };

      networking.firewall.interfaces.wt0.allowedTCPPorts = [ 11434 ];

      # Interface web para o llama.cpp local com autenticação ativa e busca via SearXNG no omega
      virtualisation.oci-containers = {
        backend = "docker";
        containers.open-webui = {
          image = "ghcr.io/open-webui/open-webui:main";
          autoStart = true;
          extraOptions = [
            "--network=host"
            "--cap-drop=ALL"
            "--security-opt=no-new-privileges:true"
          ];
          environment = {
            HOST = "127.0.0.1";
            PORT = "3080";
            OPENAI_API_BASE_URL = "http://127.0.0.1:8080/v1";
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

      users = {
        groups = {
          agents = { };
          llama-cpp = { };
        };

        users.llama-cpp = {
          isSystemUser = true;
          group = "llama-cpp";
          extraGroups = [
            "video"
            "render"
            "agents"
          ];
          home = "/var/lib/llama-cpp";
          createHome = true;
        };
      };
    };
}
