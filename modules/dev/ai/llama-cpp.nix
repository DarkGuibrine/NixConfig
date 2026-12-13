let
  models = import ./_models.nix;
in
{ config, ... }:
let
  inherit (config) inventory;
in
{
  flake.modules.nixos.llama-cpp =
    { lib, pkgs, ... }:
    let
      proxyAddr = models.host;
      serverPort = models.port;

      presetFile = pkgs.writeText "models-preset.ini" ''
        version = 1

        ${lib.concatStringsSep "\n" (
          map (
            m:
            "[${m.id}]\n${
              lib.concatStringsSep "\n" (lib.mapAttrsToList (k: v: "${k} = ${toString v}") m.preset)
            }\n"
          ) models.catalog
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

          # `fit-target` define a margem livre (headroom) reservada na GPU (~1.25 GB para o Wayland),
          # deixando ~8.75 GB utilizáveis; não fixar `gpu-layers` para permitir auto-offload MoE/parcial.
          fit = "on";
          fit-target = 1280;
          fit-ctx = 8192;
          split-mode = "none";
          main-gpu = 0;

          threads = 6; # núcleos físicos para decode/offload híbrido sem contenção de SMT
          threads-batch = 12; # threads totais para prompt processing paralelo
          batch-size = 4096;
          ubatch-size = 2048; # satura as unidades matriciais XMX Xe2 da Battlemage em prompts longos de código

          ctx-size = models.defaultCtxSize;
          parallel = 2;
          kv-unified = true;
          kv-unified-per-slot = models.defaultCtxSize;

          cache-type-k = "q8_0";
          cache-type-v = "q8_0";
          flash-attn = "on";
          cache-reuse = 256;
          jinja = true;
          reasoning-format = "deepseek";

          models-max = 1;
          sleep-idle-seconds = 600;
          metrics = true;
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
              ExecStart = "${pkgs.systemd}/lib/systemd/systemd-socket-proxyd ${proxyAddr}:${toString serverPort}";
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
        ];
      };

      networking.firewall.interfaces.wt0.allowedTCPPorts = [ 11434 ];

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
