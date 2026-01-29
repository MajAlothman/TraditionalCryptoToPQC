import os
from flask import Flask, jsonify
import psycopg2

app = Flask(__name__)


def get_db_connection():
    return psycopg2.connect(
        host=os.environ.get("DB_HOST", "postgres"),
        port=os.environ.get("DB_PORT", "5432"),
        dbname=os.environ.get("DB_NAME", "demo"),
        user=os.environ.get("DB_USER", "demo"),
        password=os.environ.get("DB_PASSWORD", "demo"),
        sslmode=os.environ.get("DB_SSLMODE", "require"),
        sslrootcert=os.environ.get("DB_SSLROOTCERT", "/certs/ca.crt"),
    )


@app.route("/")
def index():
    conn = get_db_connection()
    cur = conn.cursor()
    cur.execute("SELECT id, name, value FROM demo_table LIMIT 10;")
    rows = cur.fetchall()
    cur.close()
    conn.close()
    return jsonify({
        "status": "ok",
        "data": [{"id": r[0], "name": r[1], "value": r[2]} for r in rows],
    })


@app.route("/health")
def health():
    try:
        conn = get_db_connection()
        cur = conn.cursor()
        cur.execute("SELECT 1;")
        cur.close()
        conn.close()
        return jsonify({"status": "healthy"}), 200
    except Exception as e:
        return jsonify({"status": "unhealthy", "error": str(e)}), 500


@app.route("/tls-info")
def tls_info():
    try:
        conn = get_db_connection()
        cur = conn.cursor()
        cur.execute("SELECT ssl, version, cipher FROM pg_stat_ssl WHERE pid = pg_backend_pid();")
        row = cur.fetchone()
        cur.close()
        conn.close()
        if row:
            return jsonify({"ssl": row[0], "version": row[1], "cipher": row[2]})
        return jsonify({"ssl": False})
    except Exception as e:
        return jsonify({"error": str(e)}), 500


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
