from http.server import BaseHTTPRequestHandler, HTTPServer
import json
import pymysql
import os
from dotenv import load_dotenv

# Load environment variables from .env file
# Try local .env first, then system-wide
try:
    load_dotenv('/home/patrick/webhook-listener/.env')
except:
    load_dotenv('/etc/webhook-app/.env')

def get_db():
    return pymysql.connect(
        host=os.getenv('DB_WEBHOOK_HOST', 'localhost'),
        database=os.getenv('DB_WEBHOOK_NAME', 'webhooks'),
        user=os.getenv('DB_WEBHOOK_USER', 'webhook'),
        password=os.getenv('DB_WEBHOOK_PASSWORD', ''),
        charset="utf8mb4",
        autocommit=True,
    )


def insert_call_event(data, body):
    party = (body.get("parties") or [{}])[0]
    from_ = party.get("from") or {}
    to = party.get("to") or {}
    status = party.get("status") or {}

    sql = """
        INSERT INTO call_events
        (received_at, session_id, extension_id, owner_id, telephony_session_id,
         direction, from_number, from_name, to_number, to_name, queue_name,
         origin_type, sequence, status_code, disconnect_reason, missed_call, payload)
        VALUES (NOW(), %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
    """
    params = (
        body.get("sessionId"),
        party.get("extensionId"),
        data.get("ownerId"),
        body.get("telephonySessionId"),
        party.get("direction"),
        from_.get("phoneNumber"),
        from_.get("name"),
        to.get("phoneNumber"),
        to.get("name"),
        (party.get("uiCallInfo") or {}).get("primary", {}).get("value"),
        (body.get("origin") or {}).get("type"),
        body.get("sequence"),
        status.get("code"),
        status.get("reason"),
        int(bool(party.get("missedCall"))),
        json.dumps(data),
    )

    conn = get_db()
    try:
        with conn.cursor() as cur:
            cur.execute(sql, params)
    finally:
        conn.close()


def insert_presence_event(data, body):
    sql = """
        INSERT INTO presence_events
        (received_at, extension_id, owner_id, presence_status, user_status, dnd_status,
         dnd_status_personal, telephony_status, aggregated_telephony_status, meeting_status,
         accept_call_queue_calls, allow_see_my_presence, payload)
        VALUES (NOW(), %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
    """
    params = (
        body.get("extensionId"),
        data.get("ownerId"),
        body.get("presenceStatus"),
        body.get("userStatus"),
        body.get("dndStatus"),
        body.get("dndStatusPersonal"),
        body.get("telephonyStatus"),
        body.get("aggregatedTelephonyStatus"),
        body.get("meetingStatus"),
        int(bool(body.get("acceptCallQueueCalls"))) if "acceptCallQueueCalls" in body else None,
        body.get("allowSeeMyPresence"),
        json.dumps(data),
    )

    conn = get_db()
    try:
        with conn.cursor() as cur:
            cur.execute(sql, params)
    finally:
        conn.close()


class WebhookHandler(BaseHTTPRequestHandler):
    def do_POST(self):
        validation_token = self.headers.get("Validation-Token")
        length = int(self.headers.get("Content-Length", 0))
        raw_body = self.rfile.read(length) if length > 0 else b""

        if validation_token:
            print(f"[VALIDATION] POST token: {validation_token}")
            self.send_response(200)
            self.send_header("Validation-Token", validation_token)
            self.send_header("Content-Type", "application/json")
            self.end_headers()
            self.wfile.write(b"{}")
            return

        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.end_headers()
        self.wfile.write(json.dumps({"status": "ok"}).encode())

        try:
            data = json.loads(raw_body.decode("utf-8", errors="replace")) if raw_body else {}
        except json.JSONDecodeError as e:
            print(f"[ERROR] invalid JSON body: {e}")
            return

        event = data.get("event", "")
        body = data.get("body", {}) or {}

        if "telephony/sessions" in event:
            try:
                insert_call_event(data, body)
                print(f"[WEBHOOK] call_event gespeichert: session={body.get('sessionId')}")
            except Exception as e:
                print(f"[ERROR] DB insert fehlgeschlagen: {e}")
        elif "presence" in event:
            try:
                insert_presence_event(data, body)
                print(f"[WEBHOOK] presence_event gespeichert: extension={body.get('extensionId')}")
            except Exception as e:
                print(f"[ERROR] DB insert fehlgeschlagen: {e}")
        else:
            print(f"[WEBHOOK] Event ignoriert (unbekannter Typ): {event}")

    def do_GET(self):
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.end_headers()
        self.wfile.write(b'{"status":"ok"}')

    def log_message(self, format, *args):
        pass


HTTPServer(("127.0.0.1", 5000), WebhookHandler).serve_forever()
