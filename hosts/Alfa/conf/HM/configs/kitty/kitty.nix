{ ... }:
{
  programs.kitty = {
    enable = true;
    extraConfig = ''
      include /etc/nixos/hosts/Alfa/conf/HM/configs/kitty/kitty.conf
    '';
    settings.clear_all_shortcuts = "yes";
  };
}
