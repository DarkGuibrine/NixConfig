{ ... }:
{
  hosts.Alfa.home =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      home = {
        stateVersion = "25.11";
        fileOverlapResolution = "override";
        pointerCursor.enable = true;
      };

      programs.fish.enable = true;

      programs.starship = {
        enable = true;
        settings = lib.importTOML "${config.programs.starship.package}/share/starship/presets/nerd-font-symbols.toml";
        enableFishIntegration = true;
      };

      programs.git = {
        enable = true;
        settings = {
          user.email = "darkgui@protonmail.com";
          user.name = "DarkGui";
          credential.helper = "libsecret";
        };
      };

      home.packages = with pkgs; [
        fishPlugins.done
        fishPlugins.fzf-fish
        fishPlugins.forgit
        fishPlugins.hydro
        fzf
        fishPlugins.grc
        grc
      ];
    };
}
