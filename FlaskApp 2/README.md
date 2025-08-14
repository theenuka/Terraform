# Flask App with Podman and Terraform

This project demonstrates Infrastructure as Code (IaC) principles by deploying a Flask web application with MySQL database using Podman containers and Terraform for infrastructure management.

## 🏗️ Architecture

- **Flask Application**: Python web application with CRUD operations
- **MySQL Database**: Persistent database for storing application data
- **Podman**: Container runtime (Docker alternative)
- **Terraform**: Infrastructure as Code tool for managing containers
- **Networking**: Isolated container network for secure communication

## 📋 Prerequisites

Before you begin, ensure you have the following installed:

- **Podman** ([installation guide](https://podman.io/getting-started/installation))
- **Terraform** (version >= 1.0) ([installation guide](https://learn.hashicorp.com/tutorials/terraform/install-cli))
- **Git** (for cloning the repository)

### Verify Installation

```bash
# Check Podman
podman --version

# Check Terraform
terraform --version
```

## 🚀 Quick Start

### Option 1: Automated Deployment (Recommended)

1. **Make scripts executable:**
   ```bash
   chmod +x deploy.sh cleanup.sh
   ```

2. **Deploy the application:**
   ```bash
   ./deploy.sh
   ```

3. **Access the application:**
   Open your browser and go to [http://localhost:5000](http://localhost:5000)

4. **Clean up when done:**
   ```bash
   ./cleanup.sh
   ```

### Option 2: Manual Deployment

1. **Navigate to Terraform directory:**
   ```bash
   cd terraform
   ```

2. **Initialize Terraform:**
   ```bash
   terraform init
   ```

3. **Create configuration file:**
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars if you want to customize settings
   ```

4. **Plan the deployment:**
   ```bash
   terraform plan
   ```

5. **Apply the configuration:**
   ```bash
   terraform apply
   ```

6. **Access the application:**
   The application will be available at [http://localhost:5000](http://localhost:5000)

7. **Destroy the infrastructure:**
   ```bash
   terraform destroy
   ```

## 📁 Project Structure

```
FlaskApp 2/
├── app.py                      # Main Flask application
├── Dockerfile                  # Container image definition
├── requirements.txt            # Python dependencies
├── entrypoint.sh              # Container startup script
├── wait-for-mysql.sh          # MySQL readiness script
├── deploy.sh                  # Automated deployment script
├── cleanup.sh                 # Cleanup script
├── README.md                  # This file
├── config/
│   └── db_config.py           # Database configuration
├── templates/
│   ├── add.html               # Add item template
│   └── show.html              # Show items template
└── terraform/
    ├── main.tf                # Main Terraform configuration
    ├── variables.tf           # Variable definitions
    ├── outputs.tf             # Output definitions
    ├── terraform.tfvars.example # Example configuration
    └── README.md              # Terraform documentation
```

## 🔧 Configuration

### Environment Variables

The application supports the following environment variables:

- `DB_HOST`: Database hostname (default: mysql-db)
- `DB_USER`: Database username (default: admin)
- `DB_PASSWORD`: Database password (default: password)
- `DB_NAME`: Database name (default: mylistdb)
- `DB_PORT`: Database port (default: 3306)

### Terraform Variables

Key variables in `terraform/terraform.tfvars`:

- `app_name`: Flask application name
- `app_port`: Port to expose Flask app
- `mysql_root_password`: MySQL root password
- `mysql_database`: MySQL database name
- `mysql_user`: MySQL username
- `mysql_password`: MySQL user password

## 🐛 Troubleshooting

### Common Issues

1. **Podman not found:**
   ```bash
   # Install Podman on macOS
   brew install podman
   
   # Initialize Podman machine
   podman machine init
   podman machine start
   ```

2. **Terraform provider issues:**
   ```bash
   # Clean and reinitialize
   rm -rf .terraform .terraform.lock.hcl
   terraform init
   ```

3. **Container connection issues:**
   ```bash
   # Check container logs
   podman logs flask-app
   podman logs mysql-db
   
   # Check network connectivity
   podman network ls
   ```

4. **Port already in use:**
   ```bash
   # Find and kill process using port 5000
   lsof -ti:5000 | xargs kill -9
   ```

### Debugging Commands

```bash
# View running containers
podman ps

# View all containers (including stopped)
podman ps -a

# View container logs
podman logs <container-name>

# Execute commands in container
podman exec -it <container-name> /bin/bash

# View networks
podman network ls

# View volumes
podman volume ls

# Check Terraform state
cd terraform && terraform show
```

## 🌟 Features

- **CRUD Operations**: Create, Read, Update, Delete items
- **Persistent Storage**: MySQL data persists across container restarts
- **Health Checks**: Automatic health monitoring for containers
- **Network Isolation**: Secure container-to-container communication
- **Infrastructure as Code**: Reproducible infrastructure with Terraform
- **Podman Integration**: Uses Podman instead of Docker for container management

## 📊 Application Endpoints

- `GET /`: Welcome page
- `GET /add`: Add new item form
- `POST /add`: Submit new item
- `GET /show`: Display all items
- `GET /delete/<id>`: Delete specific item

## 🔒 Security Considerations

- Database credentials are configurable via environment variables
- Containers run in isolated network
- Health checks ensure service availability
- Sensitive variables marked as sensitive in Terraform

## 📝 Assignment Requirements Fulfilled

✅ **Flask Web Application**: Complete CRUD application  
✅ **Containerization**: Dockerized with Podman support  
✅ **Infrastructure as Code**: Terraform configuration  
✅ **Database Integration**: MySQL database with persistence  
✅ **Documentation**: Comprehensive README and setup guides  
✅ **Automation**: Deploy and cleanup scripts  
✅ **Best Practices**: Health checks, proper error handling, security  

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## 📄 License

This project is created for educational purposes as part of an Infrastructure as Code assignment.

---

**Note**: This project uses Podman instead of Docker as requested. All Docker commands have been replaced with their Podman equivalents while maintaining full functionality.
