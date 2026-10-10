{ inputs, ... }:
{
  flake-file.inputs = {
    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";
  };

  hosts.omega = {
    system = "aarch64-linux";
    homeUser = null;
    nixos = {
      # Imports - Hardware, Disco & Módulos externos
      imports = [
        ../system/omega/_hardware-configuration.nix
        ../system/omega/_disk-config.nix
        inputs.disko.nixosModules.disko
        inputs.chaotic.nixosModules.default
      ];

      # Boot & Initrd
      boot = {
        loader = {
          systemd-boot.enable = true;
          systemd-boot.configurationLimit = 10;
          efi.canTouchEfiVariables = true;
        };
        initrd.systemd.enable = true;
        tmp.useTmpfs = true;
      };

      # Nix Store Optimisation (só no omega: store em ext4)
      # No Alfa o store é CoW (ZFS), aqui hardlink economiza espaço.
      nix.optimise = {
        automatic = true;
        dates = [ "03:45" ];
      };

      # ZRAM Swap
      zramSwap = {
        enable = true;
        memoryPercent = 50;
        algorithm = "zstd";
      };

      # Networking
      networking.hostName = "omega";
      networking.networkmanager.enable = true;
      networking.enableIPv6 = true;

      # Locale & Timezone
      time.timeZone = "America/Bahia";
      i18n.defaultLocale = "pt_BR.UTF-8";

      # Users
      users = {
        mutableUsers = true;
        users.nixos = {
          isNormalUser = true;
          extraGroups = [
            "networkmanager"
            "wheel"
            "docker"
          ];
          openssh.authorizedKeys.keys = [
            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHr63aXlTSmorypxb689ApdqjEmyTKJbLtelYsvQpBdu darkgui@protonmail.com"
            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJZyQIEUCZPUJBocZGx/MUq/WWRSP6O1+rOB2kWHV6Lm u0_a369@localhost"
            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINQmhMhs1d3o0ZUS2a5i/0fsgg8FgSqCTCABhpc7hyxd"
            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBt8ohGbOnrYnmrBXIbun+TaDwQ+PFCqdoEas/vkY3qi gui@Alfa"
          ];
        };
      };

      # Getty & System Version
      services.getty.autologinUser = null;
      system.stateVersion = "25.11";
    };
  };
}