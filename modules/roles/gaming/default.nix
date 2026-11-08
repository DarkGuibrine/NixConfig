{
  roles.gaming = {
    nixos =
      { inputs, pkgs, ... }:
      let
        latencydevilPkg = inputs.latencydevil.packages.${pkgs.stdenv.hostPlatform.system}.default;
      in
      {
        imports = [ inputs.aagl.nixosModules.default ];

        environment.systemPackages = [ latencydevilPkg ];

        programs = {
          # Steam
          steam = {
            enable = true;
            remotePlay.openFirewall = true;
            dedicatedServer.openFirewall = true;
            localNetworkGameTransfers.openFirewall = true;
            extraPackages = with pkgs; [
              mangohud_git
              latencydevilPkg
            ];
            extraCompatPackages = with pkgs; [
              proton-ge-bin
              proton-cachyos
            ];
          };

          # Gamemode - governador de performance e I/O sob demanda durante o jogo
          gamemode = {
            enable = true;
            enableRenice = true;
            settings = {
              general = {
                renice = 10;
                ioprio = 0;
              };
              cpu.governor = "performance";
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

    home =
      { inputs, pkgs, ... }:
      {
        home.packages = with pkgs; [
          faugus-launcher
          heroic
          hydralauncher
          inputs.optiscaler-client.packages.${pkgs.stdenv.hostPlatform.system}.default
          prismlauncher
          protonplus
          ryubing
          vinegar
        ];
      };
  };
}
