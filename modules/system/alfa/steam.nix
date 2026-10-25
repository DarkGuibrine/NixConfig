{ ... }:
{
  hosts.Alfa.nixos =
    { pkgs, ... }:
    {
      programs = {
        # Steam
        steam = {
          enable = true;
          remotePlay.openFirewall = true;
          dedicatedServer.openFirewall = true;
          localNetworkGameTransfers.openFirewall = true;
          extraPackages = with pkgs; [
            mangohud_git
          ];
          extraCompatPackages = with pkgs; [
            proton-ge-bin
            proton-cachyos
          ];
        };

        # Gamemode - Otimizações de performance para jogos
        gamemode = {
          enable = true;
          enableRenice = true;
          settings = {
            general.renice = 10;
            general.ioprio = 0;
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
      };
    };
}
