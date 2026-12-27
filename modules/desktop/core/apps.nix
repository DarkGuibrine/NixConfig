# Pacotes gráficos comuns do desktop (independente do compositor).
_: {
  flake.modules.nixos.desktop =
    { pkgs, ... }:
    {
      # No perfil `desktop`, o Starship fica no Home Manager (integrado ao Stylix)
      programs = {
        starship.enable = false;
        fish.shellAliases = {
          gs = "git status -s";
        };
      };

      environment.systemPackages = with pkgs; [
        glib.bin
        kdePackages.kdenlive
        loupe
        nvme-cli
        xapp
        #keyguard
      ];
    };
}
