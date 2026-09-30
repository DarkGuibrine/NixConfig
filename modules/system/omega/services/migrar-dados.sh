#!/bin/sh
# Copia o que faltou na migracao: dados do MinePanel (servers + banco) e o
# routes.json do mc-router. Roda DENTRO de um container:
#
#   /home/nixos/self-host -> /src  (leitura)
#   /var/lib               -> /host (escrita)
#
#   docker run --rm -v /home/nixos/self-host:/src:ro -v /var/lib:/host \
#     -v "$PWD/migrar-dados.sh:/migrar.sh:ro" alpine sh /migrar.sh
#
# Tambem corrige a ownership do /var/lib/forgejo: o `docker cp` preservou o
# uid/gid do container (git=1000), e o Forgejo roda como o usuario `forgejo`.

set -eu

SRC=/src
H=/host

echo "MinePanel"
mkdir -p "$H/omega/minepanel/servers" "$H/omega/minepanel/data" "$H/omega/mc-router"
# `cp -a /src/x/. dest/` (e nao `cp -a /src/x dest/`) para nao criar
# servers/servers quando o destino ja existe.
for item in servers data; do
  [ -d "$SRC/minepanel/$item" ] || continue
  cp -a "$SRC/minepanel/$item/." "$H/omega/minepanel/$item/"
  printf '  %-10s %s arquivos\n' "$item" "$(find "$H/omega/minepanel/$item" -type f | wc -l)"
done

echo "mc-router"
# Sem este arquivo o container morre: o mc-router aborta se nao conseguir
# observar o routes.json, mesmo vazio.
if [ -f "$SRC/minepanel/data/proxy/routes.json" ]; then
  cp "$SRC/minepanel/data/proxy/routes.json" "$H/omega/mc-router/routes.json"
  printf '  routes.json copiado (%s mapeamentos)\n' \
    "$(grep -c ':25565' "$H/omega/mc-router/routes.json" || echo 0)"
else
  printf '{}\n' > "$H/omega/mc-router/routes.json"
  echo "  routes.json vazio (nao achei o original)"
fi

echo "ownership do Forgejo"
# O tmpfiles do modulo roda `z` em /var/lib/forgejo, mas nao recursou dentro
# de data/ — os subdiretorios vieram do docker cp com o uid do container.
chown -R 990:987 "$H/forgejo" 2>/dev/null || echo "  (uid 990:987 indisponivel aqui; veja o README)"
printf '  forgejo: %s\n' "$(stat -c '%U:%G' "$H/forgejo" 2>/dev/null)"

echo "pronto."
