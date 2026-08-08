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
  networking.hostName = "Alfa"; # Defina o nome da sua máquina

  # Firmware redistribuível (microcode AMD, firmware Intel/etc.)
  # Necessário para o updateMicrocode da CPU (ver hardware-configuration.nix)
  hardware.enableRedistributableFirmware = true;

  services = {
    xserver.enable = false; # Ativar sistema gráfico X11
    printing.enable = false;
    nordvpn = {
      enable = true;
      user = "gui";
      group = "nordvpn";
    };
  };

  ## Definição do usuário normal
  users.users.gui = {
    isNormalUser = true;
    description = "Gui";
    extraGroups = [
      "networkmanager"
      "wheel"
      "tailscale"
      "docker"
      "nordvpn"
    ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINQmhMhs1d3o0ZUS2a5i/0fsgg8FgSqCTCABhpc7hyxd"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHrTyOKfZTpfNywj/63+PvfE9rKt67sTnbe7ostVZrUP root@darkgui-vps"
    ];
  };

  ## sudo-rs
  security = {
    sudo.enable = false;
    sudo-rs = {
      enable = true;
      execWheelOnly = true;
      wheelNeedsPassword = true;
    };
  };

  system.stateVersion = "25.11"; # versao do nix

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
        ../../mods/home/home.nix
      ];
    };
  };
}
