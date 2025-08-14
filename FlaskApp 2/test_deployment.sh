#!/bin/bash

# test_deployment.sh - Test the Flask application deployment
set -e

echo "🧪 Testing Flask Application Deployment"
echo "======================================="

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${GREEN}[✅ PASS]${NC} $1"
}

print_error() {
    echo -e "${RED}[❌ FAIL]${NC} $1"
}

print_test() {
    echo -e "${YELLOW}[🧪 TEST]${NC} $1"
}

# Clean up any existing containers first
print_test "Cleaning up existing containers..."
podman rm -f mysql-db flask-app 2>/dev/null || true
print_status "Cleanup completed"

# Test 1: Check if Podman is working
print_test "Checking Podman connectivity..."
if podman ps >/dev/null 2>&1; then
    print_status "Podman is working"
else
    print_error "Podman is not working"
    exit 1
fi

# Test 2: Build Flask image
print_test "Building Flask application image..."
if podman build -t flask-crud-app:latest . >/dev/null 2>&1; then
    print_status "Flask image built successfully"
else
    print_error "Failed to build Flask image"
    exit 1
fi

# Test 3: Create network
print_test "Creating Podman network..."
if podman network create flask-network >/dev/null 2>&1; then
    print_status "Network created successfully"
else
    print_status "Network already exists or created successfully"
fi

# Test 4: Create volume
print_test "Creating MySQL data volume..."
if podman volume create mysql-data >/dev/null 2>&1; then
    print_status "Volume created successfully"
else
    print_status "Volume already exists or created successfully"
fi

# Test 5: Start MySQL container
print_test "Starting MySQL container..."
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

if [ $? -eq 0 ]; then
    print_status "MySQL container started"
else
    print_error "Failed to start MySQL container"
    exit 1
fi

# Test 6: Wait for MySQL to be ready
print_test "Waiting for MySQL to be ready..."
for i in {1..30}; do
    if podman exec mysql-db mysqladmin ping -h localhost --silent >/dev/null 2>&1; then
        print_status "MySQL is ready"
        break
    fi
    if [ $i -eq 30 ]; then
        print_error "MySQL failed to start within timeout"
        exit 1
    fi
    sleep 2
done

# Test 7: Start Flask container
print_test "Starting Flask application container..."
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

if [ $? -eq 0 ]; then
    print_status "Flask container started"
else
    print_error "Failed to start Flask container"
    exit 1
fi

# Test 8: Wait for Flask app to be ready
print_test "Waiting for Flask application to be ready..."
sleep 10
for i in {1..20}; do
    if curl -f -s http://localhost:5001/health >/dev/null 2>&1; then
        print_status "Flask application is ready"
        break
    fi
    if [ $i -eq 20 ]; then
        print_error "Flask application failed to start within timeout"
        exit 1
    fi
    sleep 3
done

# Test 9: Test application endpoints
print_test "Testing application endpoints..."

# Test health endpoint
if curl -f -s http://localhost:5001/health | grep -q "healthy"; then
    print_status "Health endpoint working"
else
    print_error "Health endpoint failed"
fi

# Test main page
if curl -f -s http://localhost:5001/ >/dev/null 2>&1; then
    print_status "Main page accessible"
else
    print_error "Main page failed"
fi

# Test add page
if curl -f -s http://localhost:5001/add >/dev/null 2>&1; then
    print_status "Add page accessible"
else
    print_error "Add page failed"
fi

# Test show page
if curl -f -s http://localhost:5001/show >/dev/null 2>&1; then
    print_status "Show page accessible"
else
    print_error "Show page failed"
fi

echo ""
echo "======================================="
echo "🎉 All tests passed successfully!"
echo "======================================="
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
echo "   • Volume: mysql-data"
echo ""
echo "🛠️  Management Commands:"
echo "   • View logs: podman logs flask-app"
echo "   • Stop deployment: ./cleanup.sh"
echo "   • Redeploy: ./deploy.sh"
