#!/usr/bin/env bash
# Importa o banco do Forgejo (MySQL) para o PostgreSQL do NixOS.
#
# ESTE PASSO SO FUNCIONA DEPOIS DO PRIMEIRO BOOT COM A CONFIG NOVA, porque
# antes disso nao existe PostgreSQL na maquina. Ate la o dump esta em
# ~/migracao-nix/dumps/forgejo.sql.
#
# Nao use `psql < dump.sql`: o mysqldump usa crase, que o PostgreSQL nao
# entende. Quem resolve isso e o pgloader, que le o MySQL pela rede e escreve
# no PostgreSQL ja traduzindo o SQL.
#
# O container `forgejo-db-1` precisa continuar no ar ate aqui — e por isso que
# a migracao nao o desliga.
#
#   ./importar-bancos.sh            mostra o que falta e roda se der
#   ./importar-bancos.sh --pgloader so imprime o comando

set -euo pipefail

DUMP="${DUMP:-$HOME/migracao-nix/dumps/forgejo.sql}"
MYSQL_C=forgejo-db-1
VERDE=$'\033[32m'; AMARELO=$'\033[33m'; VERM=$'\033[31m'; FIM=$'\033[0m'

erro() { printf '%s%s%s\n' "$VERM" "$*" "$FIM" >&2; }

[ -f "$DUMP" ] || erro "dump nao encontrado: $DUMP"

printf 'dump: %s (%s bytes, %s tabelas)\n\n' \
  "$DUMP" "$(wc -c < "$DUMP")" "$(grep -c '^CREATE TABLE' "$DUMP")"

# --- MySQL ainda de pe? -----------------------------------------------------
if ! docker ps --format '{{.Names}}' | grep -qx "$MYSQL_C"; then
  erro "container $MYSQL_C parado. Sobe ele de novo antes de importar:"
  erro "  docker start $MYSQL_C"
  exit 1
fi

MYSQL_IP=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$MYSQL_C")
[ -n "$MYSQL_IP" ] || erro "nao peguei o IP do $MYSQL_C"
printf 'mysql: %s em %s\n' "$MYSQL_C" "$MYSQL_IP"

# --- PostgreSQL do NixOS ja no ar? ------------------------------------------
if ! systemctl is-active --quiet postgresql; then
  printf '%spostgresql nao esta rodando. Voce ainda nao deu rebuild?%s\n' "$AMARELO" "$FIM"
  exit 1
fi
printf 'postgres: rodando\n\n'

# --- pgloader ---------------------------------------------------------------
nix build --no-link --print-out-paths nixpkgs#pgloader >/dev/null 2>&1 || true
PGLOADER=$(nix path-info nixpkgs#pgloader 2>/dev/null || true)
[ -n "$PGLOADER" ] || { erro "pgloader indisponivel"; exit 1; }

CMD=("$PGLOADER/bin/pgloader"
  "mysql://forgejo:forgejo@$MYSQL_IP:3306/forgejo"
  "postgresql:///forgejo")

if [ "${1:-}" = "--pgloader" ]; then
  printf 'sudo -u postgres %q' "${CMD[0]}"
  printf ' %q' "${CMD[@]:1}"
  printf '\n'
  exit 0
fi

printf 'importando (pode levar alguns minutos)...\n'
printf '  destino: postgresql:///forgejo  (local, como o usuario postgres)\n\n'

# `sudo -u postgres` para que o peer auth do socket Unix funcione: o NixOS
# mapeia o usuario do sistema para o papel de mesmo nome, e aqui queremos o
# papel `forgejo` — que e dono do banco.
sudo -u postgres "${CMD[@]}"

printf '\n'
printf '%simportado.%s conferindo...\n' "$VERDE" "$FIM"
sudo -u postgres psql -d forgejo -c '\dt' | head -n 8
sudo -u postgres psql -d forgejo -c 'select count(*) as repos from repository;'
sudo -u postgres psql -d forgejo -c 'select count(*) as users from "user";'

printf '\n%sAgora pode: docker rm -f %s%s\n' "$VERDE" "$MYSQL_C" "$FIM"
