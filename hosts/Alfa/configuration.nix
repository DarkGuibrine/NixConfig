{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{
  imports = [
    # Importa a configuração de hardware detectada
    ./hardware-configuration.nix
    ./conf/GM/imp.nix
    inputs.chaotic.nixosModules.default
  ];

  ## Configuraçãao do bootloader
  boot = {
    kernelPackages = pkgs.linuxPackages_cachyos;
    #kernelPackages = pkgs.linuxPackages_latest;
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

  ## Definição do usuário normal
  users.users.gui = {
    isNormalUser = true;
    description = "Gui";
    linger = true; # mantém user units (ex.: hermes-agent) ativos após logout
    shell = pkgs.fish;
    extraGroups = [
      "networkmanager"
      "wheel"
      "tailscale"
      "docker"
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

  ## sudo-rs
  security = {
    sudo.enable = false;
    sudo-rs = {
      enable = true;
      execWheelOnly = true;
      wheelNeedsPassword = true;
    };
  };

  system.stateVersion = "25.11"; # versao do ni

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs; };
    users.gui = {
      imports = [
        ./home.nix
      ];
    };
  };
}
