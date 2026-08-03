{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{

  ## starship
  programs.starship = {
    enable = true;
    settings = lib.importTOML "${config.programs.starship.package}/share/starship/presets/nerd-font-symbols.toml";
    enableFishIntegration = true;
  };

  ## Configuraçao Git
  programs.git = {
    enable = true;
    settings = {
      user.email = "darkgui@protonmail.com";
      user.name = "DarkGui";
      credential.helper = "libsecret";
    };
  };
  ## Pacotes extras
  home.packages = with pkgs; [
    ## Fish
    fishPlugins.done
    fishPlugins.fzf-fish
    fishPlugins.forgit
    fishPlugins.hydro
    fzf
    fishPlugins.grc
    grc
  ];

}
