{ inputs, ... }:
{
  hosts.omega = {
    system = "aarch64-linux";
    homeUser = null;
    nixos =
      { pkgs, ... }:
      {
        # Imports - Hardware, Disco & Módulos externos
        imports = [
          ./_hardware-configuration.nix
          ./_disk-config.nix
          inputs.disko.nixosModules.disko
          inputs.chaotic.nixosModules.default
        ];

        # Boot & Initrd
        boot = {
          loader = {
            systemd-boot = {
              enable = true;
              configurationLimit = 10;
            };
            efi.canTouchEfiVariables = true;
          };
          tmp.useTmpfs = true;
        };

        # Nix Store Optimisation (só no omega: store em ext4; no Alfa é ZFS CoW)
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
        networking = {
          hostName = "omega";
          networkmanager.enable = true;
          enableIPv6 = true;
        };

        # Users (mutableUsers mantido para senha local do sudo-rs)
        users = {
          mutableUsers = true;
          users.nixos = {
            isNormalUser = true;
            shell = pkgs.fish;
            extraGroups = [
              "networkmanager"
              "wheel"
              "docker"
              "podman"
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
