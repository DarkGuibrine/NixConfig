{ ... }:
{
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
        vulkan-utility-libraries
        sbctl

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
      ];

      programs.gpu-screen-recorder = {
        enable = true;
        ui.enable = false;
      };

      imports = [
        inputs.aagl.nixosModules.default
      ];

      programs.anime-game-launcher.enable = true;
      programs.anime-games-launcher.enable = true;
    };
}
