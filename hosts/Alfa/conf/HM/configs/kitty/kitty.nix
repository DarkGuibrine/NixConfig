{ ... }:
{
  # As cores/variável do tema são injetadas pelo target kitty do Stylix
  # (segue base16Scheme), então não incluímos mais theme.conf aqui.
  programs.kitty = {
    enable = true;
    extraConfig = ''
      include /etc/nixos/hosts/Alfa/conf/HM/configs/kitty/kitty.conf
    '';
    settings.clear_all_shortcuts = "yes";
  };
}
