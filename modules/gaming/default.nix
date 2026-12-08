{ inputs, ... }:
{
  flake.modules.nixos.gaming =
    { pkgs, ... }:
    {
      imports = [ inputs.aagl.nixosModules.default ];

      # aagl main ainda é 26.11 (sem branch 27.05); reativar quando subir.
      aagl.enableNixpkgsReleaseBranchCheck = false;

      boot = {
        kernelModules = [ "ntsync" ]; # Sincronização NT para Proton / Wine
        kernel.sysctl."kernel.split_lock_mitigate" = 0; # Previne penalidade a split locks em jogos e Wine
      };

      environment.variables = {
        PROTON_ENABLE_NTSYNC = "1";
        WINE_NT_SYNC = "1";
      };

      environment.systemPackages = [
        pkgs.latencydevil
        pkgs.epic-games-launcher
      ];

      programs = {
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

        anime-game-launcher.enable = true;
        anime-games-launcher.enable = true;
      };
    };
  flake.modules.homeManager.gaming =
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
