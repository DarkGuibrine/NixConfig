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
      "linuxtoys"
      "security"
      "performance"
      "network"
      "git-sync"
      "shell"
      "hardware-intel-arc"
      "audio-lowlatency"
      "desktop-greeter"
      "desktop-caches"
      "desktop-apps"
      "desktop-flatpak"
      "desktop-network"
      "desktop-locale"
      "desktop-theme"
      "desktop-luciole"
      "desktop-noctalia"
      "desktop-umbriel"
      "dev"
      "dev-tools"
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
      "desktop-shell"
      "desktop-cli"
      "desktop-kitty"
      "desktop-flatpak"
      "desktop-media"
      "desktop-network"
      "desktop-social"
      "desktop-theme"
      "desktop-zen"
      "desktop-luciole"
      "desktop-noctalia"
      "desktop-umbriel"
      "dev"
      "gaming"
    ];
  };

  flake.modules.nixos.alfa = { pkgs, ... }: {
    imports = [ inputs.chaotic.nixosModules.default ];

    # Permite compilar e avaliar derivações ARM64 (ex.: VPS omega) localmente no Alfa
    boot.binfmt.emulatedSystems = [ "aarch64-linux" ];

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
      updo = "deploy /etc/nixos#omega";
      upda = "nh os switch -a && deploy /etc/nixos#omega";
      deploy-omega = "deploy /etc/nixos#omega";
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
        "libvirtd"
        "docker"
        "video"
        "render"
        "audio"
        "gamemode"
        "agents"
        "input"
      ];
      openssh.authorizedKeys.keys = config.inventory.authorizedKeys.workstation;
    };

    system.stateVersion = "25.11";
  };
}
