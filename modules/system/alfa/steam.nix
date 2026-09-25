{ ... }:
{
  flake-file.inputs.millennium.url = "github:SteamClientHomebrew/Millennium?dir=packages/nix";

  hosts.Alfa.nixos =
    { inputs, pkgs, ... }:
    {
      programs = {
        steam = {
          enable = true;
          package = pkgs.millennium-steam;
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

      nixpkgs.overlays = [ inputs.millennium.overlays.default ];
    };
}
