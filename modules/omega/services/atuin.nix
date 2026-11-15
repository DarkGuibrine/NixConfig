{
  hosts.omega.nixos = {
    # Servidor Atuin para sincronização criptografada de histórico do shell na malha NetBird (wt0)
    services.atuin = {
      enable = true;
      host = "0.0.0.0";
      port = 8889;
      openRegistration = false;
      database.createLocally = true;
    };

    # Atualiza automaticamente a versão de collation do glibc (ex.: 2.42 -> 2.44)
    # em bancos existentes (template1, postgres, etc.) antes do CREATE DATABASE.
    systemd.services.postgresql-setup.preStart = ''
      until psql -d postgres -tAc "SELECT 1" >/dev/null 2>&1; do
        sleep 0.1
      done
      for db in $(psql -d postgres -tAc "SELECT datname FROM pg_database WHERE datallowconn"); do
        psql -d "$db" -tAc "REINDEX DATABASE \"$db\"" >/dev/null 2>&1 || true
        psql -d postgres -tAc "ALTER DATABASE \"$db\" REFRESH COLLATION VERSION" >/dev/null 2>&1 || true
      done
    '';

    networking.firewall.interfaces.wt0.allowedTCPPorts = [ 8889 ];
  };
}
