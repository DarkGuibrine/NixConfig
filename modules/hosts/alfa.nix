{ inputs, ... }:
{
  hosts.Alfa = {
    system = "x86_64-linux";
    homeUser = "gui";
    nixos =
      { pkgs, ... }:
      {
        imports = [
          ../system/alfa/_hardware-configuration.nix
          inputs.chaotic.nixosModules.default
        ];

        boot = {
          kernelPackages = pkgs.linuxPackages_cachyos;
          zfs = {
            extraPools = [ "zpool" ];
            package = pkgs.zfs_cachyos;
            forceImportRoot = false;
          };
          loader.systemd-boot.enable = true;
          loader.efi.canTouchEfiVariables = true;
          loader.systemd-boot.configurationLimit = 10;
        };

        networking.hostId = "8425e349";
        networking.hostName = "Alfa";

        hardware.enableRedistributableFirmware = true;

        services = {
          xserver.enable = false;
          printing.enable = false;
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
          ];
          openssh.authorizedKeys.keys = [
            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINQmhMhs1d3o0ZUS2a5i/0fsgg8FgSqCTCABhpc7hyxd"
            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHrTyOKfZTpfNywj/63+PvfE9rKt67sTnbe7ostVZrUP root@omega"
          ];
        };
        users.groups.i2c = { };
        hardware.i2c.enable = true;

        system.stateVersion = "25.11";
      };
  };
}
