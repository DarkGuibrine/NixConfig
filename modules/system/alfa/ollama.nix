{ ... }:
{
  hosts.Alfa.nixos =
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
        # syncModels removeria os derivados (não estão em loadModels) enquanto
        # o ollama-custom-models os recria.
        syncModels = false;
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

      # Sem regra de firewall: `wt0` já é trustedInterface (self-host.nix).
      services.open-webui = {
        enable = true;
        host = "127.0.0.1";
        port = 8080;
        environment = {
          OLLAMA_BASE_URL = "http://127.0.0.1:11434";
        };
      };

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
        wants = [ "ollama.service" ];
        requires = [ "ollama.service" ];
        after = [ "ollama.service" ];
        serviceConfig = {
          Type = "oneshot";
          User = "ollama";
          RemainAfterExit = true;
          Restart = "on-failure";
          RestartSec = "10s";
        };
        script = ''
          for i in $(seq 1 30); do
            if ${config.services.ollama.package}/bin/ollama list >/dev/null 2>&1; then break; fi
            sleep 2
          done
          ${config.services.ollama.package}/bin/ollama create qwen3.5-9b -f /etc/ollama-models/qwen.Modelfile
          ${config.services.ollama.package}/bin/ollama create gemma3-4b -f /etc/ollama-models/gemma.Modelfile
        '';
      };

      # DynamicUser/PrivateUsers desligados: com PrivateUsers=true o namespace
      # privado esconderia /dev/dri. Se ollama falhar ao iniciar, restaure
      # `RestrictNamespaces = lib.mkForce false;`.
      systemd.services.ollama = {
        serviceConfig = {
          DynamicUser = lib.mkForce false;
          PrivateUsers = lib.mkForce false;
          DeviceAllow = [ "/dev/dri rw" ];
        };
      };

      systemd.tmpfiles.rules = [
        "d /var/lib/ollama/models 0750 ollama agents -"
      ];

      users.groups.agents = { };

      users.users.ollama.extraGroups = [
        "video"
        "render"
        "agents"
      ];
    };
}
