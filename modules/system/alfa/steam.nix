{ ... }:
{
  hosts.Alfa.nixos =
    { pkgs, ... }:
    {
      programs = {
        steam = {
          enable = true;
          remotePlay.openFirewall = true;
          dedicatedServer.openFirewall = true;
          localNetworkGameTransfers.openFirewall = true;
          extraPackages = with pkgs; [
            # Steam roda isolada (FHS/bwrap): não enxerga o user env.
            mangohud_git
          ];
          extraCompatPackages = with pkgs; [
            proton-ge-bin
            proton-cachyos
          ];
        };
        gamemode.enable = true;
        gamescope = {
          enable = true;
          capSysNice = true;
        };
      };
    };
}
