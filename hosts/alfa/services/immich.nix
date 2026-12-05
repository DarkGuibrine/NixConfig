{
  # Immich desativado temporariamente no Alfa por opção do usuário.
  # Para reativar: `enable = true`, descomentar grupos/firewall e restaurar rota no `_catalog.nix` do omega.
  nixos.alfa = {
    services.immich.enable = false;
  };
}
