# Terraform configuration for Podman-based Flask application deployment
terraform {
  required_providers {
    null = {
      source  = "hashicorp/null"
      version = "~> 3.2.0"
    }
  }
  required_version = ">= 1.0"
}

# Create Podman network
resource "null_resource" "podman_network" {
  provisioner "local-exec" {
    command = "podman network create ${var.network_name} || true"
  }
}

# Build Flask application image
resource "null_resource" "build_flask_image" {
  depends_on = [null_resource.podman_network]

  provisioner "local-exec" {
    command     = "podman build -t ${var.flask_image_name}:${var.flask_image_tag} ${var.app_directory}"
    working_dir = "${path.module}/../"
  }

  triggers = {
    dockerfile_hash = filemd5("${var.app_directory}/Dockerfile")
    app_hash        = filemd5("${var.app_directory}/app.py")
  }
}

# Create MySQL data volume
resource "null_resource" "mysql_volume" {
  depends_on = [null_resource.podman_network]

  provisioner "local-exec" {
    command = "podman volume create ${var.mysql_volume_name} || true"
  }
}

# Deploy MySQL container
resource "null_resource" "mysql_container" {
  depends_on = [null_resource.mysql_volume]

  provisioner "local-exec" {
    command = <<-EOT
      podman run -d \
        --name ${var.mysql_container_name} \
        --network ${var.network_name} \
        -e MYSQL_ROOT_PASSWORD=${var.mysql_root_password} \
        -e MYSQL_DATABASE=${var.mysql_database} \
        -e MYSQL_USER=${var.mysql_user} \
        -e MYSQL_PASSWORD=${var.mysql_password} \
        -v ${var.mysql_volume_name}:/var/lib/mysql \
        -p ${var.mysql_port}:3306 \
        --restart unless-stopped \
        ${var.mysql_image}:${var.mysql_tag}
    EOT
  }

  triggers = {
    mysql_config = "${var.mysql_root_password}-${var.mysql_database}-${var.mysql_user}"
  }
}

# Wait for MySQL to be ready
resource "null_resource" "mysql_health_check" {
  depends_on = [null_resource.mysql_container]

  provisioner "local-exec" {
    command = <<-EOT
      echo "Waiting for MySQL to be ready..."
      for i in {1..30}; do
        if podman exec ${var.mysql_container_name} mysqladmin ping -h localhost --silent; then
          echo "MySQL is ready!"
          exit 0
        fi
        echo "Waiting for MySQL... ($i/30)"
        sleep 5
      done
      echo "MySQL failed to start within timeout"
      exit 1
    EOT
  }
}

# Deploy Flask application container
resource "null_resource" "flask_container" {
  depends_on = [
    null_resource.build_flask_image,
    null_resource.mysql_health_check
  ]

  provisioner "local-exec" {
    command = <<-EOT
      podman run -d \
        --name ${var.flask_container_name} \
        --network ${var.network_name} \
        -e MYSQL_HOST=${var.mysql_container_name} \
        -e MYSQL_DATABASE=${var.mysql_database} \
        -e MYSQL_USER=${var.mysql_user} \
        -e MYSQL_PASSWORD=${var.mysql_password} \
        -p ${var.flask_port}:5000 \
        --restart unless-stopped \
        ${var.flask_image_name}:${var.flask_image_tag}
    EOT
  }

  triggers = {
    flask_image = "${var.flask_image_name}:${var.flask_image_tag}"
    mysql_ready = null_resource.mysql_health_check.id
  }
}

# Health check for Flask application
resource "null_resource" "flask_health_check" {
  depends_on = [null_resource.flask_container]

  provisioner "local-exec" {
    command = <<-EOT
      echo "Waiting for Flask application to be ready..."
      for i in {1..20}; do
        if curl -f -s http://localhost:${var.flask_port}/health > /dev/null; then
          echo "Flask application is ready!"
          echo "Application URL: http://localhost:${var.flask_port}"
          exit 0
        fi
        echo "Waiting for Flask application... ($i/20)"
        sleep 3
      done
      echo "Flask application failed to start within timeout"
      exit 1
    EOT
  }
}
