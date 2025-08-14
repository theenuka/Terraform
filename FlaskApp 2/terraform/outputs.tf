output "flask_app_url" {
  description = "URL to access the Flask application"
  value       = "http://localhost:${var.flask_port}"
}

output "mysql_container_name" {
  description = "Name of the MySQL container"
  value       = var.mysql_container_name
}

output "flask_container_name" {
  description = "Name of the Flask container"
  value       = var.flask_container_name
}

output "network_name" {
  description = "Name of the Podman network"
  value       = var.network_name
}

output "mysql_volume_name" {
  description = "Name of the MySQL data volume"
  value       = var.mysql_volume_name
}
