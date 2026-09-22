# Stub HM do Ryoku — o desktop é materializado pelo módulo NixOS
# (ryoku-materialize.service). Não há homeModule no flake upstream.
# Troque conf/GM/DE/active.nix para "ryoku" para testar.
{ ... }:
{
  home.sessionVariables = {
    NIXOS_OZONE_WL = "1";
  };
}
