{ ... }:
{
  hosts.Alfa.home =
    { pkgs, ... }:
    {
      home = {
        stateVersion = "25.11";
        fileOverlapResolution = "override";
        pointerCursor.enable = true;
      };

      programs.fish.enable = true;
      programs.fzf.enable = true; # sem isto o Stylix não gera FZF_DEFAULT_OPTS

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
        fishPlugins.grc
        grc
      ];
    };
}
