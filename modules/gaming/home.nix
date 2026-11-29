{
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
