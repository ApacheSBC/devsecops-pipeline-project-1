"""Hardened local reference for the original NexusCore vulnerable-app exercise."""
import sqlite3

from flask import Flask, jsonify, render_template_string, request
import yaml

app = Flask(__name__)
app.config["MAX_CONTENT_LENGTH"] = 4096
DOCUMENTS = {"default.txt": "Fictional NexusCore demonstration.\n"}


def get_user(username):
    """Use a fresh in-memory fixture and bind user input as a SQL parameter."""
    with sqlite3.connect(":memory:") as conn:
        conn.execute("CREATE TABLE users (username TEXT PRIMARY KEY, display_name TEXT)")
        conn.execute("INSERT INTO users VALUES (?, ?)", ("demo", "Demo User"))
        return conn.execute(
            "SELECT username, display_name FROM users WHERE username = ?", (username,)
        ).fetchone()


@app.get("/health")
def health():
    return jsonify(status="ok", mode="local-simulation")


@app.get("/user")
def user():
    name = request.args.get("username", "")
    if not name or len(name) > 80:
        return jsonify(error="Invalid username"), 400
    row = get_user(name)
    if row is None:
        return jsonify(error="Not found"), 404
    return jsonify(username=row[0], display_name=row[1])


@app.get("/ping")
def ping():
    # The original exercise invoked a shell. This local lab simulates a
    # connectivity check instead; it never runs commands or contacts a host.
    host = request.args.get("host", "localhost")
    if host not in {"localhost", "127.0.0.1"}:
        return jsonify(error="Only loopback is supported"), 400
    return jsonify(host=host, mode="simulated")


@app.get("/greet")
def greet():
    name = request.args.get("name", "Guest")
    if len(name) > 80:
        return jsonify(error="Invalid name"), 400
    return render_template_string("<h1>Hello {{ name }}!</h1>", name=name)


@app.get("/load_config")
def load_config():
    raw = request.args.get("config", "{}")
    if len(raw) > 2048:
        return jsonify(error="Invalid config"), 400
    try:
        # Only a flat mapping of string keys and scalar values is accepted.
        # Reject aliases and anchors before loading to avoid recursive graphs.
        if any(isinstance(token, (yaml.tokens.AliasToken, yaml.tokens.AnchorToken))
               for token in yaml.scan(raw)):
            return jsonify(error="Invalid config"), 400
        config = yaml.safe_load(raw)
    except (yaml.YAMLError, RecursionError):
        return jsonify(error="Invalid config"), 400
    if not isinstance(config, dict) or any(
        not isinstance(key, str) or type(value) not in (str, int, float, bool, type(None))
        for key, value in config.items()
    ):
        return jsonify(error="Invalid config"), 400
    return jsonify(config)


@app.get("/read_file")
def read_file():
    # Only a fixed synthetic document is exposed; no user-controlled filesystem access.
    filename = request.args.get("file", "default.txt")
    if filename not in DOCUMENTS:
        return jsonify(error="Not found"), 404
    return app.response_class(DOCUMENTS[filename], mimetype="text/plain")


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5000, debug=False)
