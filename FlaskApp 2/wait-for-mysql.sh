#!/bin/bash

# Wait for MySQL to be ready
echo "Waiting for MySQL to be ready..."
while ! mysqladmin ping -h"${DB_HOST:-mysql-db}" -u"${DB_USER:-admin}" -p"${DB_PASSWORD:-password}" --silent; do
    echo "MySQL is not ready yet. Waiting..."
    sleep 2
done

echo "MySQL is ready! Starting Flask application..."
exec python app.py
