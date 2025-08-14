#!/bin/bash

# Script to clean up Flask app deployment
# This script destroys all infrastructure created by Terraform

set -e

echo "🧹 Cleaning up Flask App Deployment"
echo "===================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Navigate to terraform directory
cd terraform

# Check if terraform state exists
if [ ! -f "terraform.tfstate" ]; then
    print_warning "No Terraform state found. Nothing to destroy."
    exit 0
fi

# Ask for confirmation
echo ""
print_warning "This will destroy all infrastructure including containers, volumes, and networks."
read -p "Are you sure you want to proceed? (y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    print_warning "Cleanup cancelled."
    exit 0
fi

# Destroy Terraform infrastructure
print_status "Destroying Terraform infrastructure..."
terraform destroy -auto-approve

# Clean up any remaining Podman resources
print_status "Cleaning up any remaining Podman resources..."

# Stop and remove containers if they exist
for container in flask-app mysql-db; do
    if podman container exists $container; then
        print_status "Stopping and removing container: $container"
        podman stop $container || true
        podman rm $container || true
    fi
done

# Remove network if it exists
if podman network exists flask-network; then
    print_status "Removing network: flask-network"
    podman network rm flask-network || true
fi

# Remove volume if it exists
if podman volume exists mysql-data; then
    print_status "Removing volume: mysql-data"
    podman volume rm mysql-data || true
fi

# Remove built images
for image in flaskapp localhost/flaskapp; do
    if podman image exists $image; then
        print_status "Removing image: $image"
        podman rmi $image || true
    fi
done

echo ""
echo "===================================="
echo "🎉 Cleanup completed successfully!"
echo "===================================="
