{ config, inputs, ... }:
{
  hosts.Alfa = {
    system = "x86_64-linux";
    homeUser = "gui";
    roles = [
      "desktop"
      "dev"
      "gaming"
      "docker"
    ];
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
    nixos =
      { pkgs, ... }:
      {
        imports = [
          ./hardware/_hardware-configuration.nix
          inputs.chaotic.nixosModules.default
        ];

        # Permite compilar e avaliar derivações ARM64 (ex.: VPS omega) localmente no Alfa
        boot.binfmt.emulatedSystems = [ "aarch64-linux" ];

        networking = {
          hostId = "8425e349";
          hostName = "Alfa";
        };

        hardware.enableRedistributableFirmware = true;

        programs.fish.shellAliases = {
          updo = "deploy /etc/nixos#omega";
          upda = "nh os switch -a && deploy /etc/nixos#omega";
          deploy-all = "deploy /etc/nixos";
          deploy-omega = "deploy /etc/nixos#omega";
          deploy-alfa = "deploy /etc/nixos#Alfa";
        };

        services = {
          xserver.enable = false;
          printing.enable = false;
          netbird.useRoutingFeatures = "client";
        };

        nixpkgs.config.problems.handlers.cups.broken = "warn";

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
          ];
          openssh.authorizedKeys.keys = config.inventory.authorizedKeys.workstation;
        };

        system.stateVersion = "25.11";
      };
  };
}
