# Terraform Variables for Flask Application Deployment

# Application Configuration
variable "app_directory" {
  description = "Directory containing the application code"
  type        = string
  default     = "../"
}

variable "flask_image_name" {
  description = "Name for the Flask Docker image"
  type        = string
  default     = "flask-crud-app"
}

variable "flask_image_tag" {
  description = "Tag for the Flask Docker image"
  type        = string
  default     = "latest"
}

variable "flask_container_name" {
  description = "Name for the Flask container"
  type        = string
  default     = "flask-app"
}

variable "flask_port" {
  description = "Port to expose the Flask application"
  type        = number
  default     = 5000
}

# MySQL Configuration
variable "mysql_image" {
  description = "MySQL Docker image"
  type        = string
  default     = "mysql"
}

variable "mysql_tag" {
  description = "MySQL image tag"
  type        = string
  default     = "8.0"
}

variable "mysql_container_name" {
  description = "Name for the MySQL container"
  type        = string
  default     = "mysql-db"
}

variable "mysql_port" {
  description = "Port to expose MySQL"
  type        = number
  default     = 3306
}

variable "mysql_volume_name" {
  description = "Name for the MySQL data volume"
  type        = string
  default     = "mysql-data"
}

variable "mysql_root_password" {
  description = "MySQL root password"
  type        = string
  default     = "rootpassword"
  sensitive   = true
}

variable "mysql_database" {
  description = "MySQL database name"
  type        = string
  default     = "flaskdb"
}

variable "mysql_user" {
  description = "MySQL user name"
  type        = string
  default     = "flaskuser"
}

variable "mysql_password" {
  description = "MySQL user password"
  type        = string
  default     = "flaskpassword"
  sensitive   = true
}

# Network Configuration
variable "network_name" {
  description = "Name for the Podman network"
  type        = string
  default     = "flask-network"
}
