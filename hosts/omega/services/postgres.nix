{
  flake.modules.nixos.omega = {
    # Reindexa e atualiza a versão de collation do glibc (ex.: 2.42 -> 2.44)
    # APENAS nos bancos PostgreSQL onde a versão registrada divergir da versão atual do SO,
    # evitando reconstrução pesada de índices B-Tree em boots comuns.
    systemd.services.postgresql-setup.preStart = ''
      for _ in $(seq 1 100); do
        psql -d postgres -tAc "SELECT 1" >/dev/null 2>&1 && break
        sleep 0.1
      done

      MISMATCHED_DBS=$(psql -d postgres -tAc "
        SELECT datname
        FROM pg_database
        WHERE datallowconn
          AND datcollversion IS DISTINCT FROM pg_database_collation_actual_version(oid);
      " 2>/dev/null || true)

      for db in $MISMATCHED_DBS; do
        echo "Atualizando collation e reindexando banco PostgreSQL: $db"
        psql -d "$db" -tAc "REINDEX DATABASE \"$db\"" >/dev/null 2>&1 || true
        psql -d postgres -tAc "ALTER DATABASE \"$db\" REFRESH COLLATION VERSION" >/dev/null 2>&1 || true
      done
    '';
  };
}
