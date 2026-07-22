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
    #kernelPackages = pkgs.linuxPackages_cachyos;
    #kernelPackages = pkgs.linuxPackages_latest;
    kernelPackages =
      inputs.nix-packages.inputs.chaotic-nyx.legacyPackages.${pkgs.stdenv.hostPlatform.system}.linuxPackages_cachyos-lto.extend
        (_: _: {
          kernel = inputs.nix-packages.packages.${pkgs.stdenv.hostPlatform.system}.linux_cachyos-lto-v3;
        });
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

  services = {
    xserver.enable = false; # Ativar sistema gráfico X11
    printing.enable = false;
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
      ""
    ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINQmhMhs1d3o0ZUS2a5i/0fsgg8FgSqCTCABhpc7hyxd"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHrTyOKfZTpfNywj/63+PvfE9rKt67sTnbe7ostVZrUP root@darkgui-vps"
    ];
    packages = with pkgs; [ ];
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

  networking = {
    networkmanager.enable = true;
    interfaces.enp9s0.wakeOnLan.enable = true;
    firewall.allowedTCPPorts = [ ];
    firewall.allowedUDPPorts = [
    ];
  };
  services = {
    displayManager.autoLogin.enable = true;
    displayManager.autoLogin.user = "gui";
  };

  nixpkgs.config.allowUnfree = true;

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    users.gui = {
      imports = [
        ./home.nix
        ../../mods/home/home.nix
      ];
    };
  };
}
