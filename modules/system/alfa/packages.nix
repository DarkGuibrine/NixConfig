{ ... }:
{
  flake-file.inputs = {
    aagl.url = "github:ezKEa/aagl-gtk-on-nix";
    aagl.inputs.nixpkgs.follows = "nixpkgs";
  };

  hosts.Alfa.nixos =
    { inputs, pkgs, ... }:
    {
      # Não instalar `xwayland-satellite`: quem fornece o Xwayland é
      # `programs.xwayland.enable` em desktop/*.
      environment.systemPackages = with pkgs; [
        mcp-nixos

        shiru

        xapp
        php

        freerdp

        docker-compose
        distrobox_git
        distroshelf
        kdePackages.kdenlive

        gcc
        gnumake
        gitFull
        home-manager
        libva-utils
        vinegar
        opencode-desktop
        antigravity-ide-fhs
        antigravity-cli
        antigravity-acp
        cisco-packet-tracer_9

        vulkan-tools
        vulkan-utility-libraries

        wine64Packages.staging
        winetricks
        winboat

        efibootmgr
        ethtool
        dmidecode
        i2c-tools
        usbutils
        android-tools
        scrcpy
        sshfs
        glib.bin
        pciutils
        kdePackages.partitionmanager

        kdePackages.ark
        kdePackages.plasma-integration
        loupe
        onlyoffice-desktopeditors

        openrgb_git
        gpu-screen-recorder
      ];
      programs.gpu-screen-recorder = {
        enable = true;
        ui.enable = false;
      };

      imports = [
        inputs.aagl.nixosModules.default
      ];

      nix.settings = {
        extra-substituters = inputs.aagl.nixConfig.extra-substituters or [ ];
        extra-trusted-public-keys = inputs.aagl.nixConfig.extra-trusted-public-keys or [ ];
      };

      programs.anime-game-launcher.enable = true;
    };
}
