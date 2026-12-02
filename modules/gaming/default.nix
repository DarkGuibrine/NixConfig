_: {
  nixos.gaming =
    { inputs, pkgs, ... }:
    {
      imports = [ inputs.aagl.nixosModules.default ];

      environment.systemPackages = [
        pkgs.latencydevil
        pkgs.epic-games-launcher
      ];

      programs = {
        # Steam
        steam = {
          enable = true;
          remotePlay.openFirewall = true;
          localNetworkGameTransfers.openFirewall = true;
          extraPackages = with pkgs; [
            mangohud_git
            latencydevil
          ];
          extraCompatPackages = with pkgs; [
            proton-ge-bin
            proton-cachyos-bin_edge
          ];
        };

        # Gamemode - I/O e inibidor sob demanda sem interferir no scx_lavd nem no amd-pstate-epp
        gamemode = {
          enable = true;
          enableRenice = false;
          settings.general = {
            renice = 0;
            ioprio = 0;
            inhibit_screensaver = 1;
          };
        };

        # Gamescope
        gamescope = {
          enable = true;
          package = pkgs.gamescope_git;
          capSysNice = true;
          enableWsi = true;
          args = [
            "--mangoapp"
            "--expose-wayland"
            "--adaptive-sync"
          ];
        };

        # Anime Game Launchers (AAGL)
        anime-game-launcher.enable = true;
        anime-games-launcher.enable = true;
      };
    };
  home.gaming =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        faugus-launcher
        heroic
        hydralauncher
        mangojuice
        optiscaler-client
        prismlauncher
        protonplus
        ryubing
        vinegar
      ];

      programs.mangohud = {
        enable = true;
        package = pkgs.mangohud_git;
      };
    };
}
