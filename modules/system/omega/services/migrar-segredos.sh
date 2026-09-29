#!/bin/sh
# Popula /var/lib/omega/secrets a partir do stack atual em
# /home/nixos/self-host. Roda DENTRO de um container, com:
#
#   /home/nixos/self-host  -> /src  (somente leitura)
#   /var/lib               -> /host (escrita)
#
# Uso (a partir da maquina, sem sudo — exige estar no grupo docker):
#   docker run --rm -v /home/nixos/self-host:/src:ro -v /var/lib:/host \
#     -v "$PWD/migrar.sh:/migrar.sh:ro" alpine:latest sh /migrar.sh
#
# Nenhum valor de segredo aparece na linha de comando do docker: eles saem
# dos arquivos que já existem no /home/nixos/self-host, ou sao gerados la
# dentro.

set -eu

SRC=/src
DST=/host/omega/secrets

mkdir -p "$DST"
chmod 700 "$DST"

# getval <arquivo> <chave> — primeira ocorrência de "chave: valor" num YAML.
getval() {
  sed -n "s/^[[:space:]]*$2:[[:space:]]*[\"']\{0,1\}\([^\"'[:space:]]*\)[\"']\{0,1\}[[:space:]]*$/\1/p" "$1" | head -n1
}

envval() { sed -n "s/^$2=//p" "$1" | head -n1; }
# envval_or <arquivo> <chave> <padrao> — o .env atual nao tem tudo; o que
# faltava no compose estava fixo la e precisa de um padrao aqui.
envval_or() {
  v=$(envval "$1" "$2")
  [ -n "$v" ] && printf '%s' "$v" || printf '%s' "$3"
}
rand() { head -c "$1" /dev/urandom | base64 | tr -d '\n'; }
say() { printf '  %-26s %s\n' "$1" "$2"; }

echo "segredos -> $DST"

# --- NetBird ---------------------------------------------------------------
# Estas duas PRECISAM ser as mesmas do stack atual: a primeira descriptografa
# o store.db, a segunda autentica o relay no management. Gerar novas aqui
# significa perder peers e settings.
cfg=$SRC/netbird/config.yaml
getval "$cfg" authSecret > "$DST/netbird-auth.secret"
getval "$cfg" encryptionKey > "$DST/netbird-datastore.key"
rand 32 > "$DST/netbird-turn.secret"
say netbird-auth.secret "$(wc -c < "$DST/netbird-auth.secret") bytes"
say netbird-datastore.key "$(wc -c < "$DST/netbird-datastore.key") bytes"
say netbird-turn.secret "gerado"

# --- Forgejo ---------------------------------------------------------------
rand 24 > "$DST/forgejo-db.pass"
sed -n 's/^[[:space:]]*token:[[:space:]]*//p' "$SRC/forgejo-runner/runner-config.yml" |
  head -n1 > "$DST/forgejo-runner.token"
say forgejo-db.pass "gerado"
say forgejo-runner.token "$(wc -c < "$DST/forgejo-runner.token") bytes"

# --- Vaultwarden -----------------------------------------------------------
vw=$SRC/vaultwarden/.env
printf 'ADMIN_TOKEN=%s\n' "$(envval "$vw" ADMIN_TOKEN)" > "$DST/vaultwarden.env"
sed -n 's/^\(DROPBOX_APP_KEY\|DROPBOX_APP_SECRET\|DROPBOX_REFRESH_TOKEN\|DROPBOX_REMOTE_PATH\)=/\1=/p' "$vw" \
  > "$DST/offen-dropbox.env"
say vaultwarden.env "$(wc -l < "$DST/vaultwarden.env") linha(s)"
say offen-dropbox.env "$(wc -l < "$DST/offen-dropbox.env") linha(s)"

# --- SearXNG ---------------------------------------------------------------
printf 'SEARX_SECRET=%s\n' "$(envval "$SRC/searxng/.env" SEARXNG_SECRET)" > "$DST/searxng.env"
say searxng.env "SEARX_SECRET"

# --- MinePanel -------------------------------------------------------------
# O backend le JWT_SECRET / SMTP_* direto do ambiente.
cp "$SRC/minepanel/.env" "$DST/minepanel-backend.env"
say minepanel-backend.env "copiado do .env atual"

# --- Gluetun ---------------------------------------------------------------
# O compose usava interpolacao de ${VAR}; aqui o arquivo precisa trazer os
# nomes que o gluetun le de fato do ambiente.
gluetun=$SRC/gluetun-netbird/.env
apikey=$(sed -n 's/.*"apikey":"\([^"]*\)".*/\1/p' "$SRC/gluetun-netbird/docker-compose.yml" | head -n1)
{
  echo 'VPN_SERVICE_PROVIDER=protonvpn'
  echo 'VPN_TYPE=wireguard'
  printf 'WIREGUARD_PRIVATE_KEY=%s\n' "$(envval "$gluetun" PROTONVPN_WG_KEY)"
  printf 'SERVER_COUNTRIES=%s\n' "$(envval_or "$gluetun" SERVER_COUNTRIES Brazil)"
  echo 'FIREWALL=off'
  echo 'DNS_ADBLOCKING=off'
  echo 'DNS_ADDRESS=1.1.1.1'
  echo 'TZ=America/Sao_Paulo'
  printf 'HTTP_CONTROL_SERVER_AUTH_DEFAULT_ROLE={"auth":"apikey","apikey":"%s"}\n' "$apikey"
} > "$DST/gluetun.env"
printf 'GLUETUN_API_KEY=%s\n' "$apikey" > "$DST/gluetun-webui.env"
say gluetun.env "$(wc -l < "$DST/gluetun.env") variaveis"
say gluetun-webui.env "GLUETUN_API_KEY"

# --- Cliente NetBird (roda dentro do namespace do gluetun) -----------------
{
  printf 'NB_SETUP_KEY=%s\n'      "$(envval "$gluetun" NETBIRD_SETUP_KEY)"
  printf 'NB_MANAGEMENT_URL=%s\n' "$(envval "$gluetun" NETBIRD_MANAGEMENT_URL)"
  printf 'NB_ADMIN_URL=%s\n'      "$(envval "$gluetun" NETBIRD_ADMIN_URL)"
  printf 'NB_HOSTNAME=%s\n'       "$(envval "$gluetun" NETBIRD_HOSTNAME)"
} > "$DST/netbird-client.env"
say netbird-client.env "$(wc -l < "$DST/netbird-client.env") variaveis"

chmod 600 "$DST"/*
echo "pronto."
