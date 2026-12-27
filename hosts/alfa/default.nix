{ config, inputs, ... }:
{
  hosts.Alfa = {
    system = "x86_64-linux";
    homeUser = "gui";
    desktop = "umbriel";
    monitor = {
      name = "DP-1";
      width = 1920;
      height = 1080;
      refresh = 144;
      mode = "1920x1080@143.981000";
    };
    # Alfa é aplicado localmente com `nh os switch`; deploy-rs fica só para o omega.
    deploy.enable = false;

    modules = [
      "base"
      "nix"
      "caches"
      "security"
      "performance"
      "network"
      "git-sync"
      "shell"
      "hardware-intel-arc"
      "audio-lowlatency"
      "desktop"
      "desktop-greeter"
      "desktop-caches"
      "desktop-theme"
      "desktop-luciole"
      "desktop-noctalia"
      "desktop-umbriel"
      "dev"
      "gaming"
      "docker"
      "alerts"
      "monitoring"
      "observability"
      "llama-cpp"
      "open-webui"
    ];

    homeModules = [
      "base"
      "desktop"
      "desktop-theme"
      "desktop-luciole"
      "desktop-noctalia"
      "desktop-umbriel"
      "dev"
      "gaming"
      "alfa"
    ];
  };

  flake.modules.nixos.alfa = { pkgs, ... }: {
    imports = [ inputs.chaotic.nixosModules.default ];

    boot = {
      # Permite compilar e avaliar derivações ARM64 (ex.: VPS omega) localmente no Alfa
      binfmt.emulatedSystems = [ "aarch64-linux" ];
      # Permite bind nos IPs da wt0 antes do handshake NetBird concluir
      kernel.sysctl."net.ipv4.ip_nonlocal_bind" = 1;
    };

    environment.variables.NH_SHOW_ACTIVATION_LOGS = "1";

    networking = {
      hostId = "8425e349";
      hostName = "Alfa";
    };

    hardware.enableRedistributableFirmware = true;

    services = {
      xserver.enable = false;
      printing.enable = false;
      netbird.useRoutingFeatures = "client";
    };

    nixpkgs.config.problems.handlers.cups.broken = "warn";

    # Notificações críticas enviadas ao ntfy do omega via malha NetBird.
    services.infraAlerts.ntfyUrl = "http://${config.inventory.netbirdIps.omega}:2586";

    # Agente Beszel com GPU Intel Arc B570 (xe -> intel_sysfs) exposto na malha.
    monitoring.beszel = {
      listen = "${config.inventory.netbirdIps.alfa}:45876";
      skipGpu = false;
      gpuCollector = "intel_sysfs";
    };

    observability = {
      logsEndpoint = "http://${config.inventory.netbirdIps.omega}:9428/insert/loki/api/v1/push";
      exporterListenAddress = config.inventory.netbirdIps.alfa;
      exporters.zfs = true;
    };

    programs.fish.shellAliases = {
      updo = "just -d /etc/nixos -f /etc/nixos/justfile omega";
      upda = "just -d /etc/nixos -f /etc/nixos/justfile upda";
      deploy-omega = "just -d /etc/nixos -f /etc/nixos/justfile omega";
    };

    users.users.gui = {
      isNormalUser = true;
      description = "Gui";
      linger = true;
      shell = pkgs.fish;
      extraGroups = [
        "networkmanager"
        "wheel"
        "i2c"
        "docker"
        "video"
        "render"
        "audio"
        "gamemode"
        "agents"
        # `input` é adicionado pelo próprio módulo services.punktfunk.host.
        "netbird"
      ];
      openssh.authorizedKeys.keys = config.inventory.authorizedKeys.workstation;
    };

    system.stateVersion = "25.11";
  };

  flake.modules.homeManager.alfa = {
    programs.umbriel.settings.input.device = [
      {
        name = "Attack Shark X11";
        accel_profile = "flat";
        sensitivity = 0.0;
        natural_scroll = false;
      }
      {
        name = "Akko F75";
        layout = "us";
        variant = "altgr-intl";
        repeat_rate = 35;
        repeat_delay = 450;
      }
      {
        name = "AT Translated Set 2 keyboard";
        layout = "us";
        variant = "altgr-intl";
        repeat_rate = 30;
        repeat_delay = 500;
      }
    ];
  };
}
