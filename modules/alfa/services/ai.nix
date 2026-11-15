{
  hosts.Alfa.nixos =
    {
      inventory,
      lib,
      pkgs,
      ...
    }:
    let
      proxyAddr = "127.0.0.1";
      serverPort = 8080;

      # Parâmetros de sampling para coding
      codingParams = {
        temp = "0.1";
        top-p = "0.95";
        top-k = "40";
        repeat-penalty = "1.1";
      };

      # Equivalentes GGUF baixados sob demanda do HuggingFace pelo router do llama-server
      modelsPreset = {
        "qwen3-8b" = {
          hf-repo = "Qwen/Qwen3-8B-GGUF";
          hf-file = "Qwen3-8B-Q4_K_M.gguf";
          alias = "qwen3:8b";
          temp = "0.6";
          top-p = "0.95";
          top-k = "20";
          repeat-penalty = "1.1";
        };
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
            "[${name}]\n${lib.concatStringsSep "\n" (lib.mapAttrsToList (k: v: "${k} = ${v}") params)}\n"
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

          # Multi-modelo via preset; o llama.cpp baixa do HF sob demanda
          models-preset = presetFile;

          # --- GPU: Intel Arc B570 (10 GB VRAM) via Vulkan ---
          fit-target = "8500"; # ~1.5 GB de folga pro compositor Wayland
          gpu-layers = "999"; # offload total (o --fit reduz se faltar)
          split-mode = "none"; # GPU única: sem split de camadas
          main-gpu = "0";

          # --- Contexto / paralelismo ---
          ctx-size = 32768;
          parallel = 2;
          kv-unified-per-slot = 16384;

          # --- Cache ---
          cache-type-k = "q8_0";
          cache-type-v = "q8_0";
          flash-attn = "on";
          cache-reuse = "256";

          # --- Memória / carga ---
          models-max = "1";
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

              MemoryMax = "12G";
              MemorySwapMax = "4G";

              Restart = lib.mkForce "on-failure";
              RestartSec = lib.mkForce "10s";
              StartLimitIntervalSec = "5min";
              StartLimitBurst = 3;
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

      # Interface web para o llama.cpp local com busca web via SearXNG no omega
      virtualisation.oci-containers = {
        backend = "docker";
        containers.open-webui = {
          image = "ghcr.io/open-webui/open-webui:main";
          autoStart = true;
          extraOptions = [ "--network=host" ];
          environment = {
            HOST = "127.0.0.1";
            PORT = "3080";
            OPENAI_API_BASE_URL = "http://127.0.0.1:8080/v1";
            OPENAI_API_KEY = "llama-cpp-local";
            ENABLE_OLLAMA_API = "false";
            ENABLE_RAG_WEB_SEARCH = "true";
            RAG_WEB_SEARCH_ENGINE = "searxng";
            SEARXNG_QUERY_URL = "https://searxng.${inventory.domain}/search?q=<query>&format=json";
            WEBUI_AUTH = "false";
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
