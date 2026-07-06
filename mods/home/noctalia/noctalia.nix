{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.mods.noctalia;
  mkOutOfStoreSymlink = path: pkgs.runCommandLocal "symlink" {} "ln -s ${path} $out";
in {
  options.mods.noctalia = {
    enable = lib.mkEnableOption "Noctalia";
  };

  config = lib.mkIf cfg.enable {
    xdg.configFile = {
      "noctalia/settings.json".source = mkOutOfStoreSymlink "${config.mods.flakePath}/mods/home/noctalia/settings.json";
      "noctalia/colors.json".source = mkOutOfStoreSymlink "${config.mods.flakePath}/mods/home/noctalia/colors.json";
      "noctalia/plugins.json".source = mkOutOfStoreSymlink "${config.mods.flakePath}/mods/home/noctalia/plugins.json";
      "noctalia/user-templates.toml".source = mkOutOfStoreSymlink "${config.mods.flakePath}/mods/home/noctalia/user-templates.toml";
    };
  };
}
