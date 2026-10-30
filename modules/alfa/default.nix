{ inputs, ... }:
{
  hosts.Alfa = {
    system = "x86_64-linux";
    homeUser = "gui";
    nixos =
      { pkgs, ... }:
      {
        imports = [
          ./hardware/_hardware-configuration.nix
          inputs.chaotic.nixosModules.default
        ];

        networking = {
          hostId = "8425e349";
          hostName = "Alfa";
        };

        hardware.enableRedistributableFirmware = true;

        services = {
          xserver.enable = false;
          printing.enable = false;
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
          ];
          openssh.authorizedKeys.keys = [
            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINQmhMhs1d3o0ZUS2a5i/0fsgg8FgSqCTCABhpc7hyxd"
            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHrTyOKfZTpfNywj/63+PvfE9rKt67sTnbe7ostVZrUP root@omega"
          ];
        };

        system.stateVersion = "25.11";
      };
  };
}
