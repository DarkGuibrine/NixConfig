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
    deploy = {
      hostname = "localhost";
      sshUser = "gui";
      interactiveSudo = true;
      fastConnection = true;
    };

    # Tudo que esta máquina tem, na ordem de leitura.
    modules = [
      # base do sistema
      "base"
      "nix"
      "caches"
      "linuxtoys"
      "security"
      "network"
      "git-sync"
      "shell"
      # sessão gráfica: umbriel + Noctalia + Luciole
      "desktop-greeter"
      "desktop-caches"
      "desktop-apps"
      "desktop-network"
      "desktop-locale"
      "desktop-theme"
      "desktop-luciole"
      "desktop-noctalia"
      "desktop-umbriel"
      # perfis
      "dev"
      "dev-tools"
      "gaming"
      "docker"
      # serviços desta máquina
      "alerts"
      "harmonia"
      "monitoring"
    ];

    homeModules = [
      "base"
      "desktop-shell"
      "desktop-cli"
      "desktop-kitty"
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

  # Conteúdo específico do Alfa (identidade, usuário, overrides locais).
  nixos.alfa = { pkgs, ... }: {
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

    programs.fish.shellAliases = {
      updo = "deploy /etc/nixos#omega";
      upda = "nh os switch -a && deploy /etc/nixos#omega";
      deploy-all = "deploy /etc/nixos";
      deploy-omega = "deploy /etc/nixos#omega";
      deploy-alfa = "deploy /etc/nixos#Alfa";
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
