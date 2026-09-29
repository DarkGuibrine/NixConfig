#!/bin/sh
# Copia os dados do stack em /home/nixos/self-host (e dos volumes docker) para
# os StateDirectory que o NixOS usa. Roda DENTRO de um container:
#
#   netbird_netbird_data  -> /nb        (leitura)
#   netbird_dns_config    -> /dns       (leitura)
#   /home/nixos/self-host -> /src       (leitura)
#   /var/lib              -> /host      (escrita)
#
# Os containers de origem precisam estar PARADOS no momento da copia — o
# script nao para ninguem. Use migrar.sh, que faz isso na ordem certa.
#
# Idempotente no sentido de "pode rodar de novo": arquivo destino existente e
# nao vazio e preservado, e o script avisa em vez de sobrescrever.

set -eu

NB=/nb
DNS=/dns
SRC=/src
H=/host

copiar() { # copiar <src> <dest> <rotulo>
  if [ -e "$2" ] && [ -s "$2" ]; then
    printf '  %-34s JA EXISTE (preservado)\n' "$3"
    return 0
  fi
  mkdir -p "$(dirname "$2")"
  cp -a "$1" "$2"
  printf '  %-34s ok\n' "$3"
}

echo "dados -> $H"

# --- NetBird ---------------------------------------------------------------
# O management usa --datadir /var/lib/netbird-mgmt/data. store.db e o banco
# (criptografado com a chave que ja esta em secrets/netbird-datastore.key);
# idp.db tem as chaves do IdP embutido — sem ele o login cai.
mkdir -p "$H/netbird-mgmt/data"
for f in store.db idp.db events.db; do
  copiar "$NB/$f" "$H/netbird-mgmt/data/$f" "netbird-mgmt/data/$f"
done

# --- Technitium ------------------------------------------------------------
# dns.config tem a senha do console e a config; zones/ tem as zonas.
mkdir -p "$H/technitium-dns-server"
for item in dns.config webservice.config log.config apps scopes zones; do
  [ -e "$DNS/$item" ] || continue
  copiar "$DNS/$item" "$H/technitium-dns-server/$item" "technitium-dns-server/$item"
done

# --- Vaultwarden -----------------------------------------------------------
# sqlite3 + anexos + chaves.
mkdir -p "$H/vaultwarden"
for item in db.sqlite3 db.sqlite3-shm db.sqlite3-wal rsa_key.pem rsa_key.pub.pem; do
  [ -e "$SRC/vaultwarden/vw-data/$item" ] || continue
  copiar "$SRC/vaultwarden/vw-data/$item" "$H/vaultwarden/$item" "vaultwarden/$item"
done
[ -d "$SRC/vaultwarden/vw-data/attachments" ] &&
  copiar "$SRC/vaultwarden/vw-data/attachments" "$H/vaultwarden/attachments" "vaultwarden/attachments"

# --- Forgejo Actions runner -------------------------------------------------
mkdir -p "$H/forgejo-runner/default"
for item in cache; do
  [ -e "$SRC/forgejo-runner/data/$item" ] || continue
  copiar "$SRC/forgejo-runner/data/$item" "$H/forgejo-runner/default/$item" "forgejo-runner/default/$item"
done

echo "pronto."
