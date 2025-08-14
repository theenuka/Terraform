#!/bin/sh

# Wait for MySQL to be ready
echo "Waiting for MySQL to be ready..."
until nc -z ${DB_HOST:-mysql-db} ${DB_PORT:-3306}; do
    echo "MySQL is not ready yet. Waiting..."
    sleep 2
done

echo "MySQL is ready! Starting Flask application..."
exec python app.py
