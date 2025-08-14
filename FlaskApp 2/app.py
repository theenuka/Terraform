from flask import Flask, request, redirect, render_template
import mysql.connector
from mysql.connector import Error
from config.db_config import DB_CONFIG
import time
import sys

app = Flask(__name__)

def get_db_connection():
    max_retries = 10
    retry_count = 0
    
    while retry_count < max_retries:
        try:
            conn = mysql.connector.connect(**DB_CONFIG)
            return conn
        except Error as e:
            retry_count += 1
            print(f"Database connection attempt {retry_count} failed: {e}")
            if retry_count >= max_retries:
                print("Max retries reached. Exiting.")
                sys.exit(1)
            time.sleep(5)

def init_db():
    print("Initializing database...")
    conn = get_db_connection()
    cursor = conn.cursor()
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS items (
            id INT AUTO_INCREMENT PRIMARY KEY,
            content TEXT NOT NULL
        )
    """)
    conn.commit()
    cursor.close()
    conn.close()
    print("Database initialized successfully!")

@app.route("/")
def index():
    return "<h1>Hello, Welcome to your list!</h1><p><a href='/add'>Add Item</a> | <a href='/show'>View Items</a></p>"

@app.route("/health")
def health_check():
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("SELECT 1")
        cursor.fetchone()
        cursor.close()
        conn.close()
        return {"status": "healthy", "database": "connected"}, 200
    except Exception as e:
        return {"status": "unhealthy", "error": str(e)}, 500

@app.route("/add", methods=["GET", "POST"])
def add_item():
    if request.method == "POST":
        content = request.form["content"]
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("INSERT INTO items (content) VALUES (%s)", (content,))
        conn.commit()
        cursor.close()
        conn.close()
        return redirect("/show")
    return render_template("add.html")

@app.route("/show")
def show_items():
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute("SELECT * FROM items")
    items = cursor.fetchall()
    cursor.close()
    conn.close()
    return render_template("show.html", items=items)

@app.route("/delete/<int:item_id>")
def delete_item(item_id):
    conn = get_db_connection()
    cursor = conn.cursor()
    cursor.execute("DELETE FROM items WHERE id = %s", (item_id,))
    conn.commit()
    cursor.close()
    conn.close()
    return redirect("/show")

if __name__ == "__main__":
    init_db()
    app.run(debug=True,host='0.0.0.0')
