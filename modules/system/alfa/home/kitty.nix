{ ... }:
{
  hosts.Alfa.home = {
    programs.kitty = {
      enable = true;
      extraConfig = builtins.readFile ./kitty/kitty.conf;
      settings.clear_all_shortcuts = "yes";
    };
  };
}
