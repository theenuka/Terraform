# Terraform Configuration for Flask App with Podman

This directory contains Terraform configuration files to manage the infrastructure for a Flask application using Podman containers.

## Files Structure

```
terraform/
├── main.tf              # Main Terraform configuration
├── variables.tf         # Variable definitions
├── outputs.tf          # Output definitions
├── terraform.tfvars    # Variable values
└── README.md          # This file
```

## Prerequisites

1. **Terraform installed** (version >= 1.0)
2. **Podman installed** and running
3. **MySQL container** running (or external MySQL database)

## Quick Start

1. **Initialize Terraform:**
   ```bash
   terraform init
   ```

2. **Plan the deployment:**
   ```bash
   terraform plan
   ```

3. **Apply the configuration:**
   ```bash
   terraform apply
   ```

4. **Destroy the infrastructure:**
   ```bash
   terraform destroy
   ```

## Variables

- `app_name`: Name of the Flask application (default: "flaskapp")
- `app_port`: Port to expose the Flask app (default: 5000)
- `mysql_root_password`: MySQL root password (default: "password")
- `mysql_database`: MySQL database name (default: "mylistdb")
- `mysql_user`: MySQL user (default: "admin")
- `mysql_password`: MySQL user password (default: "password")

## Outputs

- `flask_app_url`: URL to access the Flask application
- `mysql_container_name`: Name of the MySQL container
- `flask_container_name`: Name of the Flask container

## Notes

- This configuration uses Podman instead of Docker
- The Flask app and MySQL database run in separate containers
- The containers are connected via a Podman network
- Persistent storage is configured for MySQL data
