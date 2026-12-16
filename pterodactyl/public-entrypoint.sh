#!/bin/sh
set -eu
umask 077
die() { printf 'Natter setup: %s\n' "$*" >&2; exit 1; }
port() {
  case "$1" in ''|*[!0-9]*) return 1;; esac
  [ "${#1}" -le 5 ] && [ "$1" -ge 1024 ] && [ "$1" -le 65535 ]
}
[ "$(id -u)" -ne 0 ] || die 'Run this image as an unprivileged user.'
port "${SERVER_PORT:-}" && port "${NATTER_MEDIA_PORT:-}" || die 'Assign an API and a media port above 1023.'
[ "$SERVER_PORT" -ne "$NATTER_MEDIA_PORT" ] || die 'Use separate API and media allocations.'
[ -n "${NATTER_PUBLIC_IP:-}" ] || die 'Set the public IPv4 address.'
[ -n "${DATABASE_URL:-}" ] || die 'Supply a PostgreSQL URL for this server.'
unset NODE_OPTIONS NODE_PATH API_PROXY_IP API_PROXY_TOKEN TRUST_PROXY NATTER_PUBLIC_URL
case "${NATTER_HOSTING_MODE:-}" in
  managed)
    [ "${NATTER_HOSTING_POLICY:-}" = /etc/natter/hosting-policy.json ] || die 'Mount the provider policy at /etc/natter/hosting-policy.json.'
    /usr/local/bin/node -e 'if(require("/opt/natter/package.json").natterHostingPolicyVersion!==1)process.exit(1)' ||
      die 'This server archive cannot enforce hosting policy version 1.'
    API_TLS_DIRECTORY=/var/lib/natter-provider-tls
    ;;
  '')
    [ -z "${NATTER_HOSTING_POLICY:-}" ] || die 'A hosting policy requires managed mode.'
    unset NATTER_HOSTING_MODE NATTER_HOSTING_POLICY
    API_TLS_DIRECTORY=/home/container/tls
    ;;
  *) die 'Invalid hosting mode.' ;;
esac
cd /opt/natter
/usr/local/bin/node -e 'if(require("node:net").isIP(process.argv[1])!==4)process.exit(1)' "$NATTER_PUBLIC_IP" ||
  die 'Set the public IPv4 address.'
export NODE_ENV=production API_BIND=0.0.0.0 MEDIA_BIND=0.0.0.0
export PORT="$SERVER_PORT" MEDIA_PORT="$NATTER_MEDIA_PORT"
export API_TLS_IP="$NATTER_PUBLIC_IP" MEDIA_PUBLIC_ADDRESS="$NATTER_PUBLIC_IP" API_TLS_DIRECTORY
export FILE_ROOT=/home/container/files
exec /usr/local/bin/node /opt/natter/server/index.mjs
