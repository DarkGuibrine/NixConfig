#!/usr/bin/env bash
# Orquestra a migracao de dados: para os containers de origem, copia para os
# StateDirectory que o NixOS usa, e volta a subir tudo.
#
# NAO precisa DE SUDO: o script usa o grupo `docker` para (a) parar os
# containers e (b) rodar um container descartavel que escreve direto em
# /var/lib. Ele nao faz o rebuild e nao mexe em nada do Nix.
#
#   ./migrar.sh            roda tudo
#   ./migrar.sh conferir   so mostra o estado, nao muda nada
#
# Os containers param por poucos segundos. O NetBird (exit node / malha) e o
# cliente dentro do gluetun NAO sao parados, so a API de management.

set -euo pipefail

AQUI="$(cd "$(dirname "$0")" && pwd)"
SAIDA="${DUMPS:-$HOME/migracao-nix/dumps}"
PARAR=(vaultwarden netbird-server dns-server forgejo)
VOLS=(-v netbird_netbird_data:/nb:ro -v netbird_dns_config:/dns:ro
      -v /home/nixos/self-host:/src:ro -v /var/lib:/host)

verde() { printf '\033[32m%s\033[0m\n' "$*"; }
amarelo() { printf '\033[33m%s\033[0m\n' "$*"; }
vermelho() { printf '\033[31m%s\033[0m\n' "$*"; }

checar() {
  local c
  for c in "${PARAR[@]}"; do
    if docker ps --format '{{.Names}}' | grep -qx "$c"; then
      printf '  %-16s %s\n' "$c" "rodando"
    else
      printf '  %-16s %s\n' "$c" "$(amarelo NAO RODANDO)"
    fi
  done
  echo
  echo "  destinos:"
  for d in /var/lib/netbird-mgmt/data/store.db \
           /var/lib/technitium-dns-server/dns.config \
           /var/lib/vaultwarden/db.sqlite3 \
           /var/lib/forgejo/repositories \
           /var/lib/omega/secrets; do
    if docker run --rm -v /var/lib:/host alpine sh -c "[ -e /host${d#/var/lib} ]"; then
      printf '  %-46s %s\n' "$d" "ok"
    else
      printf '  %-46s %s\n' "$d" "$(amarelo falta)"
    fi
  done
}

parar() {
  for c in "${PARAR[@]}"; do
    docker ps --format '{{.Names}}' | grep -qx "$c" && docker stop -t 15 "$c" >/dev/null
  done
  verde "containers de origem parados: ${PARAR[*]}"
}

copiar() {
  docker run --rm "${VOLS[@]}" -v "$AQUI:/mig:ro" alpine:latest sh /mig/migrar-dados.sh
}

forgejo() {
  echo "forgejo (repos, LFS e anexos):"
  # Layout do container -> layout do NixOS:
  #   /data/git/repositories        -> /var/lib/forgejo/repositories
  #   /data/git/lfs                 -> /var/lib/forgejo/data/lfs
  #   /data/gitea/{attachments,...} -> /var/lib/forgejo/data/
  docker exec forgejo true 2>/dev/null && echo "  (container ainda no ar; parado e mais seguro)"
  mkdir -p /tmp/forgejo-mig
  docker cp forgejo:/data/git/repositories /tmp/forgejo-mig/repositories
  docker cp forgejo:/data/git/lfs /tmp/forgejo-mig/lfs
  for d in attachments avatars repo-archive repo-avatars packages actions_log \
           actions_artifacts actions_id_token; do
    # `docker exec` nao roda em container parado, entao nao da para testar o
    # caminho antes: tenta o `docker cp` e ignora o que nao existir.
    docker cp "forgejo:/data/gitea/$d" "/tmp/forgejo-mig/$d" 2>/dev/null || rm -rf "/tmp/forgejo-mig/$d"
  done
  echo "  subpastas de dados copiadas: $(ls -1 /tmp/forgejo-mig | tr '\n' ' ')"

  docker run --rm -v /tmp/forgejo-mig:/mig:ro -v /var/lib:/host alpine sh -c '
    set -e
    # `cp -a /mig/repositories /dest` copia PARA DENTRO de /dest quando ele
    # ja existe, criando repositories/repositories. Por isso o `/.`.
    mkdir -p /host/forgejo/repositories /host/forgejo/data/lfs
    cp -a /mig/repositories/. /host/forgejo/repositories/
    cp -a /mig/lfs/. /host/forgejo/data/lfs/
    for d in attachments avatars repo-archive repo-avatars packages actions_log \
             actions_artifacts actions_id_token; do
      [ -e "/mig/$d" ] && { mkdir -p "/host/forgejo/data/$d"; cp -a "/mig/$d/." "/host/forgejo/data/$d/"; }
    done
    echo "  repos: $(find /host/forgejo/repositories -maxdepth 3 -name "*.git" | wc -l)"'

  # Os segredos do Forgejo vivem em custom/conf/<arquivo>, e o módulo NixOS
  # só os gera se o arquivo nao existir — entao trago os de hoje, senao todo
  # token OAuth e link de LFS ja emitido deixa de valer.
  mkdir -p /tmp/forgejo-conf
  docker cp forgejo:/data/gitea/conf/app.ini /tmp/forgejo-conf/app.ini
  docker run --rm -v /tmp/forgejo-conf:/mig:ro -v /var/lib:/host alpine sh -c '
    mkdir -p /host/forgejo/custom/conf
    ini=/mig/app.ini
    val() { sed -n "s/^$1 = //p" "$ini" | head -n1; }
    for pair in "INTERNAL_TOKEN internal_token" "JWT_SECRET oauth2_jwt_secret" \
                "LFS_JWT_SECRET lfs_jwt_secret"; do
      set -- $pair
      v=$(val "$1")
      [ -n "$v" ] && printf %s "$v" > "/host/forgejo/custom/conf/$2"
    done
    ls -l /host/forgejo/custom/conf | tail -n +2 | awk "{print \"  \" \$NF, \$(NF-1), \$5\"B\"}"'

  # Banco: MySQL -> PostgreSQL. O dump fica aqui; importar so depois do
  # primeiro boot, quando o postgresql do NixOS existir.
  mkdir -p "$SAIDA"
  docker exec forgejo-db-1 sh -c \
    'mysqldump -uforgejo -pforgejo --single-transaction --routines --triggers forgejo' \
    > "$SAIDA/forgejo.sql"
  echo "  dump: $SAIDA/forgejo.sql ($(wc -c < "$SAIDA/forgejo.sql") bytes, $(grep -c '^CREATE TABLE' "$SAIDA/forgejo.sql") tabelas)"

  rm -rf /tmp/forgejo-mig /tmp/forgejo-conf
}

subir() {
  for c in "${PARAR[@]}"; do
    docker ps -a --format '{{.Names}}' | grep -qx "$c" && docker start "$c" >/dev/null
  done
  verde "containers de origem no ar"
}

case "${1:-tudo}" in
  conferir) checar ;;
  forgejo) forgejo ;;
  tudo)
    echo "== conferindo antes"; checar; echo
    echo "== copiando segredos"
    docker run --rm -v /home/nixos/self-host:/src:ro -v /var/lib:/host \
      -v "$AQUI:/mig:ro" alpine:latest sh /mig/migrar-segredos.sh
    echo
    echo "== parando origem"; parar
    echo
    echo "== copiando dados"; copiar
    echo
    echo "== forgejo"; forgejo
    echo
    echo "== religando origem"; subir
    echo
    echo "== conferindo depois"; checar
    ;;
  *) echo "uso: $0 [tudo|conferir|forgejo]" >&2; exit 2 ;;
esac
