# Observabilidade Beszel: hub (omega) e agentes (um por host).
# O que muda por host é apenas `listen`, `skipGpu` e o coletor de GPU.
{ config, ... }:
let
  inherit (config) inventory;
in
{
  flake.modules.nixos.monitoring =
    { config, lib, ... }:
    {
      options.monitoring.beszel = {
        listen = lib.mkOption {
          type = lib.types.str;
          default = "127.0.0.1:45876";
          description = "Endereço em que o agente Beszel escuta (IP da wt0 quando exposto à malha).";
        };
        skipGpu = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Desliga a coleta de GPU no agente.";
        };
        gpuCollector = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          description = "Coletor de GPU do agente (ex.: intel_sysfs).";
        };
        hub = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = "Habilita o hub do Beszel neste host.";
        };
      };

      config = {
        services.beszel = {
          hub = lib.mkIf config.monitoring.beszel.hub {
            enable = true;
            host = "127.0.0.1";
            port = 8090;
          };

          agent = {
            enable = true;
            smartmon.enable = true;
            environment = {
              inherit (config.monitoring.beszel) listen;
              KEY = inventory.beszelKey;
            }
            // lib.optionalAttrs config.monitoring.beszel.skipGpu { SKIP_GPU = true; }
            // lib.optionalAttrs (config.monitoring.beszel.gpuCollector != null) {
              GPU_COLLECTOR = config.monitoring.beszel.gpuCollector;
            };
          };
        };

        # O agente escuta em loopback por padrão; exposto na wt0 exige liberar a porta.
        networking.firewall.interfaces.wt0.allowedTCPPorts = lib.optional (
          !lib.hasPrefix "127.0.0.1:" config.monitoring.beszel.listen
        ) 45876;
      };
    };
}
