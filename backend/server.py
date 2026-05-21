from __future__ import annotations

import hashlib
import json
import secrets
import sqlite3
from datetime import datetime
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, urlparse


ROOT = Path(__file__).resolve().parent
DB_PATH = ROOT / "earthsweets.db"
HOST = "127.0.0.1"
PORT = 8000


def now_iso() -> str:
    return datetime.utcnow().isoformat(timespec="seconds") + "Z"


def hash_password(password: str) -> str:
    return hashlib.sha256(password.encode("utf-8")).hexdigest()


def connect() -> sqlite3.Connection:
    db = sqlite3.connect(DB_PATH)
    db.row_factory = sqlite3.Row
    return db


def row_dict(row: sqlite3.Row) -> dict:
    return {key: row[key] for key in row.keys()}


PRODUCTS = [
    (
        "gur-cube",
        "Gur Cube (Jaggery Cube)",
        180,
        4.5,
        25,
        "assets/p-gurcube.jpg",
        "Best Seller",
        "EarthSweets Gur Cube is made from 100% pure sugarcane juice. It is natural, unrefined and free from chemicals, preservatives and additives. Perfect for daily use.",
        "Jaggery & Gur",
        120,
        320,
    ),
    (
        "gur-powder",
        "Gur Powder",
        140,
        4.6,
        22,
        "assets/p-gurpowder.jpg",
        "",
        "Fine jaggery powder for tea, desserts and everyday cooking.",
        "Gur Powder",
        95,
        280,
    ),
    (
        "gur-balls",
        "Gur Balls (Jaggery Balls)",
        150,
        4.4,
        18,
        "assets/p-gurballs.jpg",
        "",
        "Traditional jaggery balls prepared from pure sugarcane juice.",
        "Gur Balls",
        80,
        250,
    ),
    (
        "gur-pack",
        "Gur Pack (Jaggery Chunks)",
        160,
        4.5,
        10,
        "assets/p-gurpack.jpg",
        "",
        "Rustic jaggery chunks packed fresh for family use.",
        "Jaggery & Gur",
        65,
        200,
    ),
    (
        "sugarcane-sticks",
        "Sugarcane Sticks",
        60,
        4.7,
        12,
        "assets/p-cane.jpg",
        "",
        "Fresh sugarcane sticks for natural sweetness and snacking.",
        "Sugarcane",
        150,
        180,
    ),
]


def init_db() -> None:
    with connect() as db:
        db.executescript(
            """
            CREATE TABLE IF NOT EXISTS users (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              email TEXT NOT NULL UNIQUE,
              phone TEXT,
              password_hash TEXT NOT NULL,
              role TEXT NOT NULL DEFAULT 'customer',
              created_at TEXT NOT NULL
            );

            CREATE TABLE IF NOT EXISTS products (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              slug TEXT NOT NULL UNIQUE,
              name TEXT NOT NULL,
              price REAL NOT NULL,
              rating REAL NOT NULL,
              reviews INTEGER NOT NULL,
              image TEXT NOT NULL,
              badge TEXT,
              description TEXT NOT NULL,
              category TEXT NOT NULL,
              stock INTEGER NOT NULL,
              sold INTEGER NOT NULL
            );

            CREATE TABLE IF NOT EXISTS newsletters (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              email TEXT NOT NULL UNIQUE,
              created_at TEXT NOT NULL
            );

            CREATE TABLE IF NOT EXISTS orders (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              order_no TEXT NOT NULL UNIQUE,
              customer_name TEXT NOT NULL,
              customer_email TEXT NOT NULL,
              customer_phone TEXT NOT NULL,
              address TEXT NOT NULL,
              payment TEXT NOT NULL,
              courier TEXT NOT NULL,
              awb TEXT NOT NULL,
              status TEXT NOT NULL,
              total REAL NOT NULL,
              placed_at TEXT NOT NULL,
              estimated_delivery TEXT NOT NULL,
              actual_delivery TEXT
            );

            CREATE TABLE IF NOT EXISTS order_items (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              order_id INTEGER NOT NULL,
              product_name TEXT NOT NULL,
              price REAL NOT NULL,
              qty INTEGER NOT NULL,
              image TEXT NOT NULL,
              FOREIGN KEY(order_id) REFERENCES orders(id)
            );

            CREATE TABLE IF NOT EXISTS tracking_history (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              order_id INTEGER NOT NULL,
              date_time TEXT NOT NULL,
              status TEXT NOT NULL,
              location TEXT NOT NULL,
              description TEXT NOT NULL,
              FOREIGN KEY(order_id) REFERENCES orders(id)
            );
            """
        )

        user_count = db.execute("SELECT COUNT(*) AS c FROM users").fetchone()["c"]
        if user_count == 0:
            db.executemany(
                """
                INSERT INTO users (name, email, phone, password_hash, role, created_at)
                VALUES (?, ?, ?, ?, ?, ?)
                """,
                [
                    (
                        "Admin",
                        "admin@earthsweets.com",
                        "+91 98765 43210",
                        hash_password("admin123"),
                        "admin",
                        now_iso(),
                    ),
                    (
                        "Demo User",
                        "demo@earthsweets.com",
                        "+91 90000 00000",
                        hash_password("password123"),
                        "customer",
                        now_iso(),
                    ),
                ],
            )

        product_count = db.execute("SELECT COUNT(*) AS c FROM products").fetchone()["c"]
        if product_count == 0:
            db.executemany(
                """
                INSERT INTO products
                  (slug, name, price, rating, reviews, image, badge, description, category, stock, sold)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                """,
                PRODUCTS,
            )

        order_count = db.execute("SELECT COUNT(*) AS c FROM orders").fetchone()["c"]
        if order_count == 0:
            cur = db.execute(
                """
                INSERT INTO orders
                  (order_no, customer_name, customer_email, customer_phone, address, payment,
                   courier, awb, status, total, placed_at, estimated_delivery, actual_delivery)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                """,
                (
                    "ORD-1258",
                    "Ramesh Kumar",
                    "ramesh.kumar@gmail.com",
                    "+91 98765 43210",
                    "123, Green Park Street, New Delhi, Delhi - 110016, India",
                    "Cash on Delivery",
                    "Delhivery",
                    "1234567890123",
                    "Delivered",
                    420,
                    "Jun 4, 2025 10:30 AM",
                    "Jun 6, 2025",
                    "Jun 6, 2025 02:30 PM",
                ),
            )
            order_id = cur.lastrowid
            db.executemany(
                """
                INSERT INTO order_items (order_id, product_name, price, qty, image)
                VALUES (?, ?, ?, ?, ?)
                """,
                [
                    (order_id, "Gur Cube (Jaggery Cube) - 500g", 180, 1, "assets/p-gurcube.jpg"),
                    (order_id, "Gur Powder - 500g", 140, 1, "assets/p-gurpowder.jpg"),
                    (order_id, "Sugarcane Sticks - 1kg", 60, 1, "assets/p-cane.jpg"),
                ],
            )
            db.executemany(
                """
                INSERT INTO tracking_history
                  (order_id, date_time, status, location, description)
                VALUES (?, ?, ?, ?, ?)
                """,
                [
                    (order_id, "Jun 6, 2025 02:30 PM", "Delivered", "New Delhi, Delhi", "Your order has been delivered successfully."),
                    (order_id, "Jun 6, 2025 08:45 AM", "Out for Delivery", "New Delhi, Delhi", "Your order is out for delivery."),
                    (order_id, "Jun 5, 2025 09:20 AM", "Shipped", "Gurgaon, Haryana", "Your order has been shipped."),
                    (order_id, "Jun 4, 2025 02:15 PM", "Packed", "Gurgaon, Haryana", "Your order has been packed and ready to ship."),
                    (order_id, "Jun 4, 2025 10:35 AM", "Order Confirmed", "Gurgaon, Haryana", "Your order has been confirmed."),
                ],
            )


def product_payload(row: sqlite3.Row) -> dict:
    data = row_dict(row)
    if data.get("badge") == "":
        data["badge"] = None
    return data


def user_payload(row: sqlite3.Row) -> dict:
    data = row_dict(row)
    data.pop("password_hash", None)
    return data


class Handler(BaseHTTPRequestHandler):
    server_version = "EarthSweetsBackend/1.0"

    def log_message(self, fmt: str, *args) -> None:
        print("[%s] %s" % (self.log_date_time_string(), fmt % args))

    def _send(self, status: int, payload: dict | list) -> None:
        encoded = json.dumps(payload).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(encoded)))
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Headers", "Content-Type, Authorization")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        self.end_headers()
        self.wfile.write(encoded)

    def _body(self) -> dict:
        length = int(self.headers.get("Content-Length", "0"))
        if length == 0:
            return {}
        raw = self.rfile.read(length).decode("utf-8")
        return json.loads(raw or "{}")

    def do_OPTIONS(self) -> None:
        self._send(200, {"ok": True})

    def do_GET(self) -> None:
        parsed = urlparse(self.path)
        path = parsed.path.rstrip("/") or "/"

        try:
            if path == "/health":
                self._send(200, {"ok": True, "database": str(DB_PATH)})
            elif path == "/api/products":
                with connect() as db:
                    rows = db.execute("SELECT * FROM products ORDER BY id").fetchall()
                self._send(200, [product_payload(row) for row in rows])
            elif path.startswith("/api/products/"):
                slug = path.split("/")[-1]
                with connect() as db:
                    row = db.execute("SELECT * FROM products WHERE slug = ?", (slug,)).fetchone()
                if row is None:
                    self._send(404, {"error": "Product not found"})
                else:
                    self._send(200, product_payload(row))
            elif path == "/api/admin/dashboard":
                self._send(200, admin_dashboard())
            elif path == "/api/orders/track":
                query = parse_qs(parsed.query).get("query", ["ORD-1258"])[0]
                self._send_order(query)
            else:
                self._send(404, {"error": "Not found"})
        except Exception as exc:
            self._send(500, {"error": str(exc)})

    def do_POST(self) -> None:
        parsed = urlparse(self.path)
        path = parsed.path.rstrip("/") or "/"

        try:
            if path == "/api/auth/login":
                self._login()
            elif path == "/api/auth/signup":
                self._signup()
            elif path == "/api/newsletter":
                self._newsletter()
            else:
                self._send(404, {"error": "Not found"})
        except sqlite3.IntegrityError as exc:
            self._send(409, {"error": str(exc)})
        except Exception as exc:
            self._send(500, {"error": str(exc)})

    def _login(self) -> None:
        data = self._body()
        email = str(data.get("email", "")).strip().lower()
        password = str(data.get("password", ""))
        with connect() as db:
            row = db.execute("SELECT * FROM users WHERE email = ?", (email,)).fetchone()
        if row is None or row["password_hash"] != hash_password(password):
            self._send(401, {"error": "Invalid email or password"})
            return
        self._send(200, {"token": secrets.token_hex(16), "user": user_payload(row)})

    def _signup(self) -> None:
        data = self._body()
        name = str(data.get("name", "")).strip()
        email = str(data.get("email", "")).strip().lower()
        phone = str(data.get("phone", "")).strip()
        password = str(data.get("password", ""))
        if not name or not email or not password:
            self._send(400, {"error": "Name, email and password are required"})
            return
        with connect() as db:
            cur = db.execute(
                """
                INSERT INTO users (name, email, phone, password_hash, role, created_at)
                VALUES (?, ?, ?, ?, 'customer', ?)
                """,
                (name, email, phone, hash_password(password), now_iso()),
            )
            row = db.execute("SELECT * FROM users WHERE id = ?", (cur.lastrowid,)).fetchone()
        self._send(201, {"token": secrets.token_hex(16), "user": user_payload(row)})

    def _newsletter(self) -> None:
        data = self._body()
        email = str(data.get("email", "")).strip().lower()
        if "@" not in email:
            self._send(400, {"error": "Valid email is required"})
            return
        with connect() as db:
            db.execute(
                "INSERT OR IGNORE INTO newsletters (email, created_at) VALUES (?, ?)",
                (email, now_iso()),
            )
        self._send(200, {"ok": True, "message": "Subscribed"})

    def _send_order(self, query: str) -> None:
        query = query.replace("#", "").strip()
        with connect() as db:
            order = db.execute(
                "SELECT * FROM orders WHERE order_no = ? OR awb = ?",
                (query, query),
            ).fetchone()
            if order is None:
                self._send(404, {"error": "Order not found"})
                return
            items = db.execute("SELECT * FROM order_items WHERE order_id = ?", (order["id"],)).fetchall()
            history = db.execute(
                "SELECT date_time, status, location, description FROM tracking_history WHERE order_id = ? ORDER BY id DESC",
                (order["id"],),
            ).fetchall()
        payload = row_dict(order)
        payload["items"] = [row_dict(row) for row in items]
        payload["history"] = [row_dict(row) for row in history]
        self._send(200, payload)


def admin_dashboard() -> dict:
    with connect() as db:
        total_products = db.execute("SELECT COUNT(*) AS c FROM products").fetchone()["c"]
        total_sold = db.execute("SELECT COALESCE(SUM(sold), 0) AS c FROM products").fetchone()["c"]
        avg_rating = db.execute("SELECT AVG(rating) AS c FROM products").fetchone()["c"] or 0
        low_stock = db.execute("SELECT COUNT(*) AS c FROM products WHERE stock < 75").fetchone()["c"]
        top = db.execute("SELECT name, image, sold, sold * price AS revenue FROM products ORDER BY sold DESC LIMIT 5").fetchall()

    sales_values = [22000, 28000, 38000, 42000, 65000, 45000, 70000]
    order_values = [145, 110, 160, 130, 210, 175, 195]
    labels = ["May 29", "May 30", "May 31", "Jun 1", "Jun 2", "Jun 3", "Jun 4"]

    return {
        "stats": [
            {"label": "Total Orders", "value": f"{int(total_sold * 3.9):,}", "delta": "15.6%"},
            {"label": "Total Sales", "value": "Rs. 245,850", "delta": "18.3%"},
            {"label": "Total Customers", "value": "856", "delta": "12.8%"},
            {"label": "Total Products", "value": str(total_products), "delta": "5.2%"},
            {"label": "Avg. Rating", "value": f"{avg_rating:.1f}", "delta": "2.1%"},
        ],
        "sales": {"labels": labels, "values": sales_values},
        "orders": {"labels": labels, "values": order_values},
        "recent_orders": [
            {"id": "#ORD-1258", "customer": "Ramesh Kumar", "date": "Jun 4, 2025", "amount": "Rs. 1250.00", "status": "Delivered"},
            {"id": "#ORD-1257", "customer": "Priya Sharma", "date": "Jun 4, 2025", "amount": "Rs. 850.00", "status": "Shipped"},
            {"id": "#ORD-1256", "customer": "Amit Verma", "date": "Jun 3, 2025", "amount": "Rs. 1500.00", "status": "Processing"},
            {"id": "#ORD-1255", "customer": "Neha Singh", "date": "Jun 3, 2025", "amount": "Rs. 650.00", "status": "Delivered"},
            {"id": "#ORD-1254", "customer": "Sanjay Patel", "date": "Jun 2, 2025", "amount": "Rs. 980.00", "status": "Cancelled"},
        ],
        "top_products": [row_dict(row) for row in top],
        "mini_stats": [
            {"label": "Low Stock Products", "value": str(low_stock), "link": "View Products"},
            {"label": "Out of Stock Products", "value": "0", "link": "View Products"},
            {"label": "New Customers", "value": "34", "link": "View Customers"},
            {"label": "Pending Reviews", "value": "7", "link": "View Reviews"},
            {"label": "Active Coupons", "value": "12", "link": "View Coupons"},
        ],
    }


if __name__ == "__main__":
    init_db()
    print(f"EarthSweets backend running at http://{HOST}:{PORT}")
    print(f"SQLite database: {DB_PATH}")
    ThreadingHTTPServer((HOST, PORT), Handler).serve_forever()
