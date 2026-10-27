{ inputs, ... }:
{
  hosts.Alfa = {
    system = "x86_64-linux";
    homeUser = "gui";
    nixos =
      { lib, pkgs, ... }:
      {
        # Imports - Hardware & Módulos externos
        imports = [
          ../system/alfa/_hardware-configuration.nix
          inputs.chaotic.nixosModules.default
        ];

        # Boot & Kernel (CachyOS)
        boot = {
          kernelPackages = pkgs.linuxPackages_cachyos;
          zfs = {
            package = pkgs.zfs_cachyos;
            forceImportRoot = false;
          };

          loader = {
            # Limine em modules/system/alfa/limine.nix
            systemd-boot.enable = lib.mkForce false;
            efi.canTouchEfiVariables = true;
          };
        };

        # Networking
        networking.hostId = "8425e349";
        networking.hostName = "Alfa";

        # Hardware
        hardware.enableRedistributableFirmware = true;

        # Services
        services = {
          xserver.enable = false;
          printing.enable = false;
          zfs = {
            autoScrub.enable = true;
            trim.enable = true;
          };
          sanoid = {
            enable = true;
            templates.default = {
              hourly = 24;
              daily = 7;
              monthly = 1;
              autoprune = true;
              autosnap = true;
            };
            datasets."zpool/home" = {
              useTemplate = [ "default" ];
              recursive = true;
            };
          };
        };

        # Users & Groups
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
          ];
          openssh.authorizedKeys.keys = [
            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINQmhMhs1d3o0ZUS2a5i/0fsgg8FgSqCTCABhpc7hyxd"
            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHrTyOKfZTpfNywj/63+PvfE9rKt67sTnbe7ostVZrUP root@omega"
          ];
        };
        users.groups.i2c = { };
        hardware.i2c.enable = true;

        # System Version
        system.stateVersion = "25.11";
      };
  };
}
