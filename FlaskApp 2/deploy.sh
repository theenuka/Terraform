#!/bin/bash

# Script to deploy Flask app using Podman and Terraform
# This script demonstrates Infrastructure as Code principles

set -e

echo "🚀 Starting Flask App Deployment with Podman and Terraform"
echo "============================================================"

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

# Check if Podman is installed
if ! command -v podman &> /dev/null; then
    print_error "Podman is not installed. Please install Podman first."
    exit 1
fi

# Check if Terraform is installed
if ! command -v terraform &> /dev/null; then
    print_error "Terraform is not installed. Please install Terraform first."
    exit 1
fi

print_status "Podman and Terraform are installed ✓"

# Navigate to terraform directory
cd terraform

# Initialize Terraform
print_status "Initializing Terraform..."
terraform init

# Copy example terraform.tfvars if it doesn't exist
if [ ! -f "terraform.tfvars" ]; then
    print_status "Creating terraform.tfvars from example..."
    cp terraform.tfvars.example terraform.tfvars
fi

# Plan Terraform deployment
print_status "Planning Terraform deployment..."
terraform plan

# Ask for confirmation
echo ""
read -p "Do you want to proceed with the deployment? (y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    print_warning "Deployment cancelled."
    exit 0
fi

# Apply Terraform configuration
print_status "Applying Terraform configuration..."
terraform apply -auto-approve

# Get outputs
print_status "Deployment completed! Getting information..."
APP_URL=$(terraform output -raw flask_app_url)
MYSQL_CONTAINER=$(terraform output -raw mysql_container_name)
FLASK_CONTAINER=$(terraform output -raw flask_container_name)

echo ""
echo "============================================================"
echo "🎉 Deployment Successful!"
echo "============================================================"
echo "Flask App URL: $APP_URL"
echo "MySQL Container: $MYSQL_CONTAINER"
echo "Flask Container: $FLASK_CONTAINER"
echo ""
echo "You can now access your Flask application at: $APP_URL"
echo ""
echo "To view container logs:"
echo "  podman logs $FLASK_CONTAINER"
echo "  podman logs $MYSQL_CONTAINER"
echo ""
echo "To destroy the infrastructure:"
echo "  cd terraform && terraform destroy"
echo "============================================================"
