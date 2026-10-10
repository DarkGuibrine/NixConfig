{ ... }:
{
  flake-file.inputs = {
    aagl.url = "github:ezKEa/aagl-gtk-on-nix";
    aagl.inputs.nixpkgs.follows = "nixpkgs";
  };

  hosts.Alfa.nixos =
    { inputs, pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        # --- Ferramentas de Desenvolvimento e Build ---
        gcc
        gnumake
        gitFull
        home-manager
        mcp-nixos

        # --- Containers e Virtualização ---
        docker-compose
        distrobox_git
        distroshelf

        # --- Utilitários de Sistema e Hardware ---
        efibootmgr
        ethtool
        dmidecode
        i2c-tools
        usbutils
        pciutils
        libva-utils
        vulkan-tools
        vulkan-utility-libraries

        # --- Acesso Remoto e Rede ---
        freerdp
        sshfs
        android-tools
        scrcpy
        cisco-packet-tracer_9

        # --- Wine ---
        wine64Packages.staging
        winetricks
        winboat

        # --- KDE ---
        kdePackages.kdenlive
        kdePackages.partitionmanager
        kdePackages.ark
        kdePackages.plasma-integration

        # --- Mídia e Gráficos ---
        loupe
        onlyoffice-desktopeditors

        # --- Diversos ---
        xapp
        php
        glib.bin
        openrgb_git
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
