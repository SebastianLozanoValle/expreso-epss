#!/usr/bin/env bash
# Entorno LOCAL blindado. Guía: LOCAL.md
#   dev/local.sh db           enciende Postgres en Docker (solo 127.0.0.1)
#   dev/local.sh arriba       construye y enciende TODO lo de este repo en Docker
#   dev/local.sh dc <args…>   docker compose de este repo (logs, ps, run, watch, down…)
#   dev/local.sh con <cmd…>   corre <cmd> con dev/local.env y sin ninguna clave del .env personal
#   dev/local.sh restaurar <archivo.dump>   carga una copia YA anonimizada
#   dev/local.sh borrar       apaga y borra SOLO la base de Docker de este proyecto
set -euo pipefail
cd "$(dirname "$0")/.."
red() { docker network inspect modular-dev >/dev/null 2>&1 || docker network create modular-dev >/dev/null; }
dc() { red; docker compose --env-file dev/local.env -f dev/compose.yml "$@"; }

blindar() {
  # Lo que esté en el .env personal y no en dev/local.env entra VACÍO: godotenv,
  # Next y pydantic no pisan una variable ya definida, así que no se cuela nada real.
  local f k
  for f in .env .env.*; do
    case "$f" in *.example|*.template) continue ;; esac
    [ -f "$f" ] || continue
    while IFS= read -r k; do export "$k="; done < <(sed -nE 's/^[[:space:]]*(export[[:space:]]+)?([A-Za-z_][A-Za-z0-9_]*)[[:space:]]*=.*/\2/p' "$f")
  done
  set -a; . dev/local.env; set +a
  local v u
  for v in DATABASE_URL DIRECT_URL APP_DATABASE_URL; do
    u="${!v:-}"; [ -z "$u" ] && continue
    [[ "$u" =~ ^[a-z+]+://([^@/]*@)?(127\.0\.0\.1|localhost)(:[0-9]+)?/ && ! "$u" =~ [?\&](host|hostaddr|service)= ]] || { echo "✗ $v no es local: no se arranca." >&2; exit 1; }
  done
}

case "${1:-}" in
  db) dc up -d --wait db ;;
  arriba) dc --profile app up -d --build --wait ;;
  dc) shift; dc --profile app "$@" ;;
  con) shift; blindar; exec "$@" ;;
  restaurar)
    [ -f "${2:-}" ] || { echo "uso: dev/local.sh restaurar <archivo.dump>" >&2; exit 1; }
    dc up -d --wait db
    # shellcheck disable=SC2016
    dc exec -T db sh -c 'dropdb --force --if-exists -U dev "$POSTGRES_DB" && createdb -U dev "$POSTGRES_DB" && pg_restore -U dev -d "$POSTGRES_DB" --no-owner --exit-on-error' < "$2"
    # Los permisos del rol de la app no viajan en la copia.
    if [ -f dev/roles.sql ]; then dc exec -T db sh -c 'psql -q -v ON_ERROR_STOP=1 -U dev -d "$POSTGRES_DB"' < dev/roles.sql; fi
    echo "✓ copia restaurada" ;;
  borrar) dc --profile app down -v ;;
  *) sed -n '2,9p' "$0"; exit 1 ;;
esac
