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

      # Starship configuration via Stylix
      programs.starship = {
        enable = true;
        configFile = ./starship/starship.toml;
      };

      # btop configuration via Stylix
      programs.btop = {
        enable = true;
        configFile = ./btop/btop.conf;
      };

      # Stylix: garantir que as variáveis de ambiente do tema estejam disponíveis
      home.sessionVariables = {
        BAT_THEME = "base16";
        DELTA_FEATURES = "base16";
        FZF_DEFAULT_OPTS = "--color=16";
      };

      # Configurações adicionais para ferramentas que usam Stylix
      programs.bat = {
        enable = true;
        theme = "base16";
      };

      programs.delta = {
        enable = true;
        features = [ "base16" ];
      };

      programs.lazygit = {
        enable = true;
        config = {
          gui = {
            theme = {
              selectedLineBgColor = [ "base01" "" ];
              selectedRangeBgColor = [ "base01" "" ];
            };
          };
        };
      };
    };
}