#!/usr/bin/env bash
# Legt Datenbank und Tabellen für webhook-listener an.
#
# Verwendung:
#   scripts/create_schema.sh                 # Zugangsdaten aus .env
#   scripts/create_schema.sh --root          # als root per Socket (sudo mysql)
#
# Das Passwort wird über MYSQL_PWD übergeben, nicht als Kommandozeilenargument,
# damit es nicht in der Prozessliste landet.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
SQL_FILE="$PROJECT_DIR/sql/schema.sql"
ENV_FILE="$PROJECT_DIR/.env"

if [[ ! -f "$SQL_FILE" ]]; then
    echo "Fehler: $SQL_FILE nicht gefunden" >&2
    exit 1
fi

if [[ "${1:-}" == "--root" ]]; then
    # Socket-Auth als root, kein Passwort nötig
    sudo mysql < "$SQL_FILE"
    echo "Schema angelegt (als root)."
    exit 0
fi

if [[ ! -f "$ENV_FILE" ]]; then
    echo "Fehler: $ENV_FILE fehlt. Vorlage: .env.example" >&2
    exit 1
fi

# .env einlesen, ohne sie auszuführen
get_var() {
    grep -E "^$1=" "$ENV_FILE" | head -n1 | cut -d= -f2- | sed -e 's/^"//' -e 's/"$//'
}

DB_HOST="$(get_var DB_WEBHOOK_HOST)"
DB_USER="$(get_var DB_WEBHOOK_USER)"
DB_PASSWORD="$(get_var DB_WEBHOOK_PASSWORD)"

: "${DB_HOST:=localhost}"

if [[ -z "$DB_USER" ]]; then
    echo "Fehler: DB_WEBHOOK_USER in $ENV_FILE nicht gesetzt" >&2
    exit 1
fi

MYSQL_PWD="$DB_PASSWORD" mysql -h "$DB_HOST" -u "$DB_USER" < "$SQL_FILE"
echo "Schema angelegt (Benutzer: $DB_USER, Host: $DB_HOST)."
