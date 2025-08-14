#!/bin/bash

# deploy_final.sh - Final working deployment script for Flask App with Podman
# This version uses the correct environment variables and ports

set -e

echo "🚀 Deploying Flask App with Podman (Final Version)"
echo "==================================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_step() {
    echo -e "${BLUE}[STEP]${NC} $1"
}

# Check if Podman is installed and running
if ! command -v podman &> /dev/null; then
    print_error "Podman is not installed. Please install Podman first."
    exit 1
fi

if ! podman ps &> /dev/null; then
    print_error "Podman is not running. Please start Podman machine first:"
    print_status "Run: podman machine init && podman machine start"
    exit 1
fi

print_status "Podman is ready ✅"

# Clean up any existing containers
print_step "Cleaning up existing containers..."
podman rm -f flask-app mysql-db 2>/dev/null || true

# Clean up and recreate network
print_step "Setting up network..."
podman network rm flask-network 2>/dev/null || true
podman network create flask-network

# Clean up and recreate volume
print_step "Setting up MySQL data volume..."
podman volume rm mysql-data 2>/dev/null || true
podman volume create mysql-data

# Build Flask application image
print_step "Building Flask application image..."
podman build -t flask-crud-app:latest .

# Start MySQL container
print_step "Starting MySQL container..."
podman run -d \
    --name mysql-db \
    --network flask-network \
    -e MYSQL_ROOT_PASSWORD=rootpassword \
    -e MYSQL_DATABASE=flaskdb \
    -e MYSQL_USER=flaskuser \
    -e MYSQL_PASSWORD=flaskpassword \
    -v mysql-data:/var/lib/mysql \
    -p 3307:3306 \
    --restart unless-stopped \
    mysql:8.0

# Wait for MySQL to be ready
print_step "Waiting for MySQL to be ready..."
for i in {1..30}; do
    if podman exec mysql-db mysqladmin ping -h localhost --silent 2>/dev/null; then
        print_status "MySQL is ready!"
        break
    fi
    if [ $i -eq 30 ]; then
        print_error "MySQL failed to start within 150 seconds"
        exit 1
    fi
    echo "Waiting for MySQL... ($i/30)"
    sleep 5
done

# Start Flask application container
print_step "Starting Flask application container..."
podman run -d \
    --name flask-app \
    --network flask-network \
    -e DB_HOST=mysql-db \
    -e DB_NAME=flaskdb \
    -e DB_USER=flaskuser \
    -e DB_PASSWORD=flaskpassword \
    -p 5001:5000 \
    --restart unless-stopped \
    flask-crud-app:latest

# Wait for Flask app to be ready
print_step "Waiting for Flask application to be ready..."
sleep 10
for i in {1..20}; do
    if curl -f -s http://localhost:5001/health > /dev/null 2>&1; then
        print_status "Flask application is ready!"
        break
    fi
    if [ $i -eq 20 ]; then
        print_warning "Flask application may still be starting..."
        break
    fi
    echo "Waiting for Flask application... ($i/20)"
    sleep 3
done

echo ""
echo "==================================================="
echo "🎉 Deployment completed successfully!"
echo "==================================================="
echo ""
echo "🌐 Application URLs:"
echo "   • Main App: http://localhost:5001"
echo "   • Health Check: http://localhost:5001/health"
echo "   • Add Data: http://localhost:5001/add"
echo "   • View Data: http://localhost:5001/show"
echo ""
echo "🐳 Container Status:"
podman ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
echo ""
echo "📊 Resource Usage:"
echo "   • Network: flask-network"
echo "   • Volume: mysql-data (persistent MySQL data)"
echo "   • MySQL Port: 3307 (mapped to container port 3306)"
echo "   • Flask Port: 5001 (mapped to container port 5000)"
echo ""
echo "🛠️  Management Commands:"
echo "   • View Flask logs: podman logs flask-app"
echo "   • View MySQL logs: podman logs mysql-db"
echo "   • Connect to MySQL: podman exec -it mysql-db mysql -u flaskuser -p flaskdb"
echo "   • Stop deployment: ./cleanup.sh"
echo "   • View container stats: podman stats"
echo ""
echo "✅ Your Infrastructure as Code Flask application is now running!"
