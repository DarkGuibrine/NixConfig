{
  # Serviços base presentes em absolutamente todas as máquinas
  common.nixos = {
    # NetBird - VPN Mesh (WireGuard-based)
    services.netbird.enable = true;

    # Firewall & Network
    networking = {
      nftables.enable = true;
      firewall.enable = true;
    };
  };

  # UI do NetBird apenas em máquinas com o perfil `desktop`
  roles.desktop.nixos = {
    services.netbird.ui.enable = true;
  };

  # Daemon do Docker isolado em um perfil próprio para não pesar em futuros hosts leves
  roles.docker.nixos = {
    virtualisation.docker = {
      enable = true;
      autoPrune.enable = true;
      daemon.settings = {
        log-driver = "json-file";
        log-opts = {
          "max-size" = "20m";
          "max-file" = "3";
        };
      };
    };
  };
}
