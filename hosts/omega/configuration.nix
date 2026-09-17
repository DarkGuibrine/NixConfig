{
  config,
  lib,
  pkgs,
  inputs,
  vars,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    inputs.disko.nixosModules.disko
    inputs.chaotic.nixosModules.default
    ./disk-config.nix
    ./config/imp.nix
  ];

  boot = {
    loader = {
      systemd-boot.enable = true;
      systemd-boot.configurationLimit = 10;
      efi.canTouchEfiVariables = true;
    };
    initrd.systemd.enable = true;
    tmp.useTmpfs = true;
  };

  zramSwap = {
    enable = true;
    memoryPercent = 50;
    algorithm = "zstd";
  };

  networking.hostName = vars.hostname;
  networking.networkmanager.enable = true;
  networking.enableIPv6 = true;

  time.timeZone = vars.timezone;
  i18n.defaultLocale = vars.locale;

  users = {
    mutableUsers = true; # senha via `passwd` sobrevive a rebuilds
    users.${vars.username} = {
      isNormalUser = true;
      extraGroups = [
        "networkmanager" # gerir rede sem root
        "wheel" # permite sudo
        "docker" # gerir containers (equivale a root: tradeoff consciente)
      ];
      openssh.authorizedKeys.keys = vars.sshKey;
    };
  };

  services.getty.autologinUser = null;
  system.stateVersion = "25.11"; # Did you read the comment?
}
