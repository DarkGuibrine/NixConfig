{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.mods.thunar = {
    enable = lib.mkEnableOption "thunar";
  };

  config = lib.mkIf config.mods.thunar.enable {

    programs.xfconf.enable = true;

    programs.thunar = {
      enable = true;

      plugins = with pkgs; [
        thunar-archive-plugin
        thunar-vcs-plugin
        thunar-volman
      ];
    };

    services = {
      gvfs.enable = true;
      tumbler.enable = true;
    };
  };
}
