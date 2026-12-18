#!/bin/sh
# Instala a página links numa VPS Alpine Linux (OpenRC + nginx + cron).
#
# Como root, clone primeiro o repositório para /var/www/links:
#   apk add git
#   git clone https://github.com/ruisjz/links.git /var/www/links
#   sh /var/www/links/deploy/install.sh
#
# Para usar outra porta (por defeito 8080):
#   PORT=8081 sh /var/www/links/deploy/install.sh
#
# Pode voltar a correr o script sem problema, por exemplo depois de mudar o links.conf.

set -eu

DIR=/var/www/links
PORT="${PORT:-8080}"
CONF=/etc/nginx/http.d/links.conf

say() { printf '\n==> %s\n' "$*"; }
die() { echo "$*" >&2; exit 1; }

[ "$(id -u)" -eq 0 ] || die "Corra o script como root (ou com doas/sudo)."
[ -d "$DIR/.git" ]   || die "Não encontrei o repositório em $DIR. Clone-o primeiro (ver o topo do script)."
case "$PORT" in ''|*[!0-9]*) die "PORT tem de ser um número." ;; esac

say "A instalar o nginx e o git"
if apk info -e nginx >/dev/null 2>&1; then
    apk add --quiet git
else
    apk add --quiet nginx git
    # O site de exemplo do nginx usa a porta 80: não precisamos dele.
    rm -f /etc/nginx/http.d/default.conf
fi

say "A criar o utilizador 'links' (só serve para atualizar a página)"
getent group links >/dev/null 2>&1 || addgroup -S links
id links >/dev/null 2>&1 || adduser -S -D -H -h "$DIR" -s /sbin/nologin -G links links
chown -R links:links "$DIR"

say "A configurar o nginx na porta $PORT"
sed "s/8080/$PORT/g" "$DIR/deploy/nginx/links.conf" > "$CONF"
nginx -t
rc-update add nginx default >/dev/null 2>&1 || true
if rc-service nginx status >/dev/null 2>&1; then rc-service nginx reload; else rc-service nginx start; fi

say "A ativar a atualização automática (de 5 em 5 minutos)"
cat > /etc/crontabs/links <<EOF
# Atualiza a página links a partir do GitHub (criado pelo install.sh)
*/5 * * * * git -C $DIR pull --ff-only --quiet 2>&1 | logger -t links-update
EOF
chmod 600 /etc/crontabs/links
rc-update add crond default >/dev/null 2>&1 || true
if rc-service crond status >/dev/null 2>&1; then rc-service crond restart; else rc-service crond start; fi

say "A testar"
if wget -qO- "http://127.0.0.1:$PORT/healthz" >/dev/null 2>&1; then
    echo "Tudo pronto: http://127.0.0.1:$PORT responde."
    echo "Falta apontar o HAProxy para este servidor, na porta $PORT."
else
    die "O nginx não respondeu na porta $PORT. Veja: tail /var/log/nginx/error.log"
fi
