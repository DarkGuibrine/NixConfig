{ lib, ... }:
{
  flake.modules.homeManager.desktop-kitty = {
    programs.kitty = {
      enable = true;
      # mkAfter: o `include` do tema do Stylix vem antes deste arquivo.
      extraConfig = lib.mkAfter (builtins.readFile ./assets/kitty.conf);
      settings.clear_all_shortcuts = "yes";
    };
  };
}
