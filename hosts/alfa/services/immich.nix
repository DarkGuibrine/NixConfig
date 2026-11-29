{
  # Immich desativado temporariamente no Alfa por opção do usuário.
  # Para reativar: `enable = true`, descomentar grupos/firewall e restaurar rota no `_catalog.nix` do omega.
  nixos.alfa = {
    services.immich.enable = false;

    # services.immich = {
    #   enable = true;
    #   host = inventory.netbirdIps.alfa;
    #   port = 2283;
    #   mediaLocation = "/var/lib/immich";
    #   accelerationDevices = [ "/dev/dri/renderD128" ];
    # };
    # users.users.immich.extraGroups = [ "video" "render" ];
    # networking.firewall.interfaces.wt0.allowedTCPPorts = [ 2283 ];
  };
}
