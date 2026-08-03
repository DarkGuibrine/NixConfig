{
  config,
  lib,
  inputs,
  ...
}:
let
  vars = import ./vars.nix;
in
{
  imports = [
    ./hardware-configuration.nix
    inputs.disko.nixosModules.disko
    inputs.chaotic.nixosModules.default
    ./disk-config.nix
    ./config/imp.nix
  ];

  boot = {
    #kernelPackages = pkgs.linuxPackages_cachyos-lts;
    loader = {
      systemd-boot.enable = true;
      systemd-boot.configurationLimit = 10;
      efi = {
        canTouchEfiVariables = true;
        efiSysMountPoint = "/boot";
      };
    };
    initrd.systemd.enable = true;
  };

  systemd.targets.multi-user.enable = true;

  networking.hostName = vars.hostname;
  networking.networkmanager.enable = true;
  networking.enableIPv6 = true;

  time.timeZone = vars.timezone;
  i18n.defaultLocale = vars.locale;

  users = {
    mutableUsers = false;
    users.${vars.username} = {
      isNormalUser = true;
      extraGroups = [
        "networkmanager"
        "wheel"
        "docker"
      ];
      openssh.authorizedKeys.keys = vars.sshKey;
    };
    users.godot = {
      isNormalUser = true;
      extraGroups = [
      ];
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHd9zC2Hux0OW57hQ2djiisa2jyTrZOQcS2FLFkQohvI rangelsm2013@gmail.com"
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHr63aXlTSmorypxb689ApdqjEmyTKJbLtelYsvQpBdu darkgui@protonmail.com"
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIbKfzdNXMkQ0ADyH+Hgx7uqRx3HdJ0Y+PFZ3lmYz8Q0 rangelsm2013@gmail.com"
      ];
    };
  };

  # Enable passwordless sudo.
  security.sudo.extraRules = [
    {
      users = [ vars.username ];
      commands = [
        {
          command = "ALL";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];

  ## Config do fish
  ## Fish como shell de login via módulo compartilhado
  mods.fish.enable = true;

  programs.starship = {
    enable = true;
    settings = lib.importTOML "${config.programs.starship.package}/share/starship/presets/nerd-font-symbols.toml";
  };

  services.getty.autologinUser = null;
  ## allowUnfree vem do mods.nix (nix-helper.nix)
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  system.stateVersion = "25.11"; # Did you read the comment?
}
