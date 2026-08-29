{ ... }:
{
  programs.kitty = {
    enable = true;
    extraConfig = ''
      include /etc/nixos/hosts/Alfa/conf/HM/configs/kitty/kitty.conf
      include /etc/nixos/hosts/Alfa/conf/HM/configs/kitty/theme.conf
    '';
    settings.clear_all_shortcuts = "yes";
  };
}
