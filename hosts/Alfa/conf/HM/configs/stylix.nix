# O tema é gerenciado em uma única fonte de verdade no módulo NixOS:
# conf/GM/configs/stylix.nix.
#
# Como o Stylix do NixOS detecta/importa o Home Manager automaticamente
# (stylix.homeManagerIntegration.autoImport) e os alvos por usuário seguem o
# tema do sistema (followSystem), este arquivo fica vazio de propósito.
#
# Ajustes por usuário, se um dia forem necessários, podem ser declarados aqui
# (ex.: stylix.targets.noctalia.enable, stylix.polarity, ...).
{ ... }:
{
}
