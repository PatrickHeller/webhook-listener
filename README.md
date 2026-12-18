# webhook-listener

Kleiner HTTP-Listener (Python, Port 5000 auf 127.0.0.1), der Webhook-Events entgegennimmt und in MariaDB speichert.

- `telephony/sessions`-Events → Tabelle `call_events`
- `presence`-Events → Tabelle `presence_events`
- Andere Events werden nur geloggt.
- Die Route `/` (GET) liefert `{"status":"ok"}` als Health-Check.
- Öffentlich erreichbar über Cloudflare Tunnel als `webhook.example.com`.

## Datenbank anlegen

    scripts/create_schema.sh          # mit Zugangsdaten aus .env
    scripts/create_schema.sh --root   # als root per sudo mysql

Das Skript führt `sql/schema.sql` aus (idempotent, `IF NOT EXISTS`).

## Setup

    python3 -m venv .venv
    .venv/bin/pip install -r requirements.txt
    cp .env.example .env   # Werte eintragen
    .venv/bin/python webhook.py

Konfiguration über `.env` (siehe `.env.example`). Die `.env` wird nicht ins Repo committet.
