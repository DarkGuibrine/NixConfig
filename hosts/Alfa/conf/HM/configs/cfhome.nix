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
  programs.git.settings = {
    enable = true;
    user.email = "darkgui@protonmail.com";
    user.name = "DarkGui";
    credential.helper = "store";
  };
  programs.kitty = {
    enable = true;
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
