#!/usr/bin/env bash
# PARA / RELIGA o stack de docker-compose antigo.
#
# POR QUE ISSO E OBRIGATORIO (e nao e "apontar DNS")
# `nixos-rebuild switch` nao conhece containers que subiram por
# `docker compose up`. Eles continuam no ar e ficam com as portas:
#
#   netbird-traefik  80, 443    -> nginx falha ao subir
#   dns-server       53         -> technitium-dns-server falha ao subir
#   gluetun          8000, 8001, 8388, 8888 -> o gluetun do Nix falha
#   minepanel-*      8091, 3002
#   fp-dash          8089
#
# ATENCAO — gluetun e netbird-client
# Eles precisam ser parados tambem (o do Nix quer as mesmas portas), e o
# gluetun e o exit node da sua malha. Se voce chega nesta maquina pelo
# tunel do NetBird que sai por aqui, o `./parar-stack-antigo.sh parar` te
# desconecta. Nao rode isso sem um acesso que NAO passe por aqui.
#
# So faz `docker stop`, nunca `rm`: o rollback e `./parar-stack-antigo.sh voltar`.
#
#   ./parar-stack-antigo.sh            mostra o estado
#   ./parar-stack-antigo.sh parar      para
#   ./parar-stack-antigo.sh voltar     religa

set -euo pipefail

VERDE=$'\033[32m'; AMARELO=$'\033[33m'; VERM=$'\033[31m'; FIM=$'\033[0m'

# Todos os containers que tem compose por tras.
compose() {
  docker ps -a --filter 'label=com.docker.compose.project' \
    --format '{{.Names}}' | sort
}

# Portas que o stack novo precisa e quem esta com elas.
portas() {
  local p dono
  for p in 80 443 53 8000 8001 8388 8888 8091 3002 8089 8080; do
    dono=$(docker ps --format '{{.Names}}|{{.Ports}}' |
      grep -E "0\.0\.0\.0:$p->" | cut -d'|' -f1 | paste -sd, - || true)
    # `if` e nao `[ ... ] && printf`: com `set -e` um && que falha no lado
    # esquerdo aborta o script inteiro — era o que fazia `parar` morrer antes
    # do primeiro `docker stop`.
    if [ -n "$dono" ]; then
      printf '  %-6s %s\n' "$p" "$dono"
    fi
  done
}

mostrar() {
  local n
  n=$(compose | wc -l)
  printf 'containers do stack antigo (%s no ar):\n' "$n"
  compose | sed 's/^/  /'
  echo
  printf 'portas que o stack novo precisa:\n'
  portas
}

parar() {
  mostrar
  cat <<'EOF'

------------------------------------------------------------------------
 O gluetun e o exit node da sua malha. Se voce chega nesta maquina pelo
 tunel do NetBird que sai por aqui, o comando abaixo te desconecta.
 Certifique-se de ter um acesso alternativo (SSH publico) antes.
------------------------------------------------------------------------
EOF

  # Traefik primeiro: e o que segura 80/443 e o seu TLS hoje.
  docker stop -t 15 netbird-traefik >/dev/null 2>&1 || true

  local c
  while read -r c; do
    docker stop -t 15 "$c" >/dev/null 2>&1 && printf '  parado: %s\n' "$c"
  done < <(compose)

  echo
  printf '%sstack antigo parado.%s\n' "$VERDE" "$FIM"
  printf '  rollback: %s voltar\n' "$0"
}

voltar() {
  local c
  while read -r c; do
    docker start "$c" >/dev/null 2>&1 && printf '  no ar: %s\n' "$c"
  done < <(compose)
  echo
  printf '%sstack antigo religado.%s\n' "$VERDE" "$FIM"
}

case "${1:-mostrar}" in
  mostrar) mostrar ;;
  parar) parar ;;
  voltar) voltar ;;
  *) echo "uso: $0 [mostrar|parar|voltar]" >&2; exit 2 ;;
esac
