{ ... }:
{
  hosts.Alfa.nixos =
    { config, lib, pkgs, ... }:
    let
      proxyAddr = "127.0.0.1";
      ollamaPort = 11434;
      codingModels = [
        "qwen2.5-coder:3b"      # ⭐ Principal: melhor coding < 4B
        "qwen2.5-coder:1.5b"    # Fallback ultra-rápido
        "deepseek-coder:1.3b"   # Alternativa forte (menor deepseek-coder disponível)
        "granite-code:3b"       # Boa alternativa IBM
      ];
      chatModels = [
        "qwen2.5:3b"            # Chat geral leve
      ];
      allModels = lib.lists.concatLists [ codingModels chatModels ];
    in
    {
      environment.systemPackages = with pkgs; [
        ollama
        oterm
      ];

      services.ollama = {
        enable = true;
        host = proxyAddr;
        port = ollamaPort;
        package = pkgs.ollama-vulkan;
        loadModels = [ ];  # Desabilitado: ollama-custom-models gerencia tudo
        syncModels = false;
        user = "ollama";
        group = "agents";
        environmentVariables = {
          OLLAMA_FLASH_ATTENTION = "1";
          OLLAMA_KV_CACHE_TYPE = "q8_0";      # KV cache quantizado (economiza VRAM)
          OLLAMA_NUM_CTX = "16384";           # 16k contexto (32k gasta mais VRAM)
          OLLAMA_NUM_PARALLEL = "2";          # 2 requisições paralelas (B570 aguenta)
          OLLAMA_MAX_LOADED_MODELS = "2";     # Mantém 2 modelos quentes
          OLLAMA_KEEP_ALIVE = "10m";          # Mantém carregado 10min
          # Otimizações Intel Arc
          OLLAMA_GPU_LAYERS = "999";          # Offload máximo pra GPU
          OLLAMA_VULKAN_DEVICE = "0";         # Primeiro device Vulkan
        };
      };

      services.open-webui = {
        enable = true;
        host = "127.0.0.1";
        port = 8080;
        environment = {
          OLLAMA_BASE_URL = "http://127.0.0.1:11434";
          ANONYMIZED_TELEMETRY = "false";
        };
      };

      # Modelfiles com parâmetros otimizados para coding
      environment.etc = {
        "ollama-models/qwen2.5-coder-3b.Modelfile".text = ''
          FROM qwen2.5-coder:3b
          PARAMETER num_predict -1
          PARAMETER temperature 0.1
          PARAMETER top_p 0.95
          PARAMETER repeat_penalty 1.1
          PARAMETER stop "<|endoftext|>"
          PARAMETER stop "<|im_end|>"
        '';
        "ollama-models/qwen2.5-coder-1.5b.Modelfile".text = ''
          FROM qwen2.5-coder:1.5b
          PARAMETER num_predict -1
          PARAMETER temperature 0.1
          PARAMETER top_p 0.95
          PARAMETER repeat_penalty 1.1
        '';
        "ollama-models/deepseek-coder-1.3b.Modelfile".text = ''
          FROM deepseek-coder:1.3b
          PARAMETER num_predict -1
          PARAMETER temperature 0.1
          PARAMETER top_p 0.95
          PARAMETER repeat_penalty 1.1
        '';
        "ollama-models/granite-code-3b.Modelfile".text = ''
          FROM granite-code:3b
          PARAMETER num_predict -1
          PARAMETER temperature 0.1
          PARAMETER top_p 0.95
          PARAMETER repeat_penalty 1.1
        '';
      };

      # Serviço que cria modelos customizados APÓS o ollama subir
      systemd.services.ollama-custom-models = {
        description = "Cria modelos Ollama otimizados para coding";
        wantedBy = [ "multi-user.target" ];
        wants = [ "ollama.service" ];
        requires = [ "ollama.service" ];
        after = [ "ollama.service" ];
        serviceConfig = {
          Type = "oneshot";
          User = "ollama";
          RemainAfterExit = true;
          Restart = "on-failure";
          RestartSec = "10s";
          # Timeout generoso pra downloads iniciais
          TimeoutStartSec = "10min";
        };
        script = ''
          set -euo pipefail
          OLLAMA_BIN="${config.services.ollama.package}/bin/ollama"

          # Aguarda ollama ficar pronto
          for i in $(seq 1 60); do
            if $OLLAMA_BIN list >/dev/null 2>&1; then break; fi
            sleep 2
          done

          # Modelos base que precisam existir antes de criar os customizados
          base_models=(
            "qwen2.5-coder:3b"
            "qwen2.5-coder:1.5b"
            "deepseek-coder:1.3b"
            "granite-code:3b"
            "qwen2.5:3b"            # Chat geral leve
          )

          # Puxa modelos base se não existirem
          for base in "''${base_models[@]}"; do
            if ! $OLLAMA_BIN list | grep -q "^$base "; then
              echo "Puxando modelo base: $base"
              $OLLAMA_BIN pull "$base"
            else
              echo "Modelo base $base já existe"
            fi
          done

          # Cria modelos customizados (só se não existirem)
          for model in \
            "qwen2.5-coder-3b:/etc/ollama-models/qwen2.5-coder-3b.Modelfile" \
            "qwen2.5-coder-1.5b:/etc/ollama-models/qwen2.5-coder-1.5b.Modelfile" \
            "deepseek-coder-1.3b:/etc/ollama-models/deepseek-coder-1.3b.Modelfile" \
            "granite-code-3b:/etc/ollama-models/granite-code-3b.Modelfile"
          do
            name="''${model%%:*}"
            file="''${model##*:}"
            if ! $OLLAMA_BIN list | grep -q "^$name "; then
              echo "Criando modelo customizado: $name"
              $OLLAMA_BIN create "$name" -f "$file"
            else
              echo "Modelo $name já existe, pulando"
            fi
          done
        '';
      };

      # Acesso ao device Vulkan/DRM para Intel Arc
      systemd.services.ollama = {
        serviceConfig = {
          DynamicUser = lib.mkForce false;
          PrivateUsers = lib.mkForce false;
          DeviceAllow = [ "/dev/dri rw" ];
          # Limites de recursos
          MemoryMax = "12G";        # Limite seguro (10GB VRAM + RAM)
          MemorySwapMax = "4G";
          # Reinício inteligente
          Restart = "on-failure";
          RestartSec = "10s";
          StartLimitIntervalSec = "5min";
          StartLimitBurst = 3;
        };
      };

      systemd.tmpfiles.rules = [
        "d /var/lib/ollama/models 0750 ollama agents -"
        "d /etc/ollama-models 0755 root root -"
      ];

      users.groups.agents = { };

      users.users.ollama = {
        extraGroups = [ "video" "render" "agents" ];
        # Home dir pro ollama guardar cache
        home = "/var/lib/ollama";
        createHome = true;
      };
    };
}
