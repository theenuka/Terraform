# Assignment Documentation: Infrastructure as Code with Flask App

## Overview
This assignment demonstrates Infrastructure as Code (IaC) principles by deploying a Flask web application using Podman containers and Terraform for infrastructure management.

## Assignment Requirements Fulfilled

### 1. Flask Web Application ✅
- **Complete CRUD application** with MySQL database integration
- **Routes implemented**:
  - `/` - Welcome page
  - `/add` - Add new items (GET/POST)
  - `/show` - Display all items
  - `/delete/<id>` - Delete specific items
- **Database operations**: Create, Read, Delete functionality
- **Template rendering** with proper HTML templates

### 2. Containerization with Podman ✅
- **Dockerfile** optimized for Flask application
- **Multi-stage approach** with proper dependency management
- **Health checks** implemented for container monitoring
- **Environment variable support** for configuration
- **Podman-specific configurations** instead of Docker

### 3. Infrastructure as Code with Terraform ✅
- **Complete Terraform configuration** in `/terraform/` directory
- **Provider configuration** for Podman
- **Resource definitions**:
  - Podman network for container communication
  - Persistent volume for MySQL data
  - MySQL container with proper configuration
  - Flask application container with dependencies
- **Variable management** with `variables.tf` and `terraform.tfvars`
- **Output definitions** for accessing deployed resources

### 4. Database Integration ✅
- **MySQL 8.0** database container
- **Persistent storage** using Podman volumes
- **Database initialization** with proper schema
- **Connection management** with retry logic
- **Environment-based configuration** for different environments

### 5. Automation and Scripts ✅
- **`deploy.sh`** - Automated deployment script
- **`cleanup.sh`** - Infrastructure cleanup script
- **`entrypoint.sh`** - Container startup with MySQL readiness check
- **Color-coded output** for better user experience
- **Error handling** and validation

### 6. Documentation ✅
- **Comprehensive README.md** with setup instructions
- **Architecture documentation** explaining the system design
- **Troubleshooting guide** for common issues
- **API endpoint documentation**
- **Configuration examples** and best practices

### 7. Security and Best Practices ✅
- **Sensitive variables** marked appropriately in Terraform
- **Network isolation** between containers
- **Health checks** for service monitoring
- **Proper error handling** in application code
- **Resource cleanup** procedures

## Technical Implementation

### Architecture
```
┌─────────────────┐    ┌─────────────────┐
│   Flask App     │    │   MySQL DB      │
│   (Port 5000)   │◄──►│   (Port 3306)   │
│                 │    │                 │
└─────────────────┘    └─────────────────┘
         │                       │
         └───────────────────────┘
              Podman Network
                (flask-network)
```

### Key Technologies
- **Python 3.10** with Flask framework
- **MySQL 8.0** for data persistence
- **Podman** for containerization
- **Terraform** for Infrastructure as Code
- **Shell scripting** for automation

### File Structure
```
FlaskApp 2/
├── app.py                      # Main Flask application
├── Dockerfile                  # Container definition
├── requirements.txt            # Python dependencies
├── deploy.sh                   # Deployment automation
├── cleanup.sh                  # Cleanup automation
├── config/db_config.py         # Database configuration
├── templates/                  # HTML templates
├── terraform/                  # Terraform configuration
│   ├── main.tf                # Main configuration
│   ├── variables.tf           # Variable definitions
│   ├── outputs.tf             # Output definitions
│   └── terraform.tfvars.example
└── README.md                   # Documentation
```

## Deployment Process

### Prerequisites Check
1. Podman installation verification
2. Terraform installation verification
3. System compatibility check

### Infrastructure Provisioning
1. Terraform initialization
2. Provider plugin installation
3. Resource planning and validation
4. Infrastructure deployment

### Application Deployment
1. Container image building
2. Network creation
3. MySQL container deployment
4. Flask application container deployment
5. Health check validation

### Verification
1. Service accessibility testing
2. Database connectivity verification
3. Application functionality testing

## Assignment Deliverables

✅ **Source Code**: Complete Flask application with all features  
✅ **Terraform Configuration**: Infrastructure as Code implementation  
✅ **Documentation**: Comprehensive setup and usage guides  
✅ **Automation Scripts**: Deploy and cleanup automation  
✅ **Container Configuration**: Optimized Dockerfile and scripts  
✅ **Database Schema**: MySQL integration with persistence  

## Innovation Beyond Requirements

### Additional Features Implemented
- **Automated deployment** with user-friendly scripts
- **Comprehensive error handling** and validation
- **Health monitoring** for all services
- **Color-coded terminal output** for better UX
- **Modular configuration** for easy customization
- **Cross-platform compatibility** (macOS focus as requested)

### Best Practices Applied
- **Separation of concerns** in code organization
- **Configuration management** via environment variables
- **Resource isolation** using container networks
- **Proper secret management** in Terraform
- **Comprehensive documentation** for maintainability

## Conclusion

This assignment successfully demonstrates Infrastructure as Code principles by:

1. **Automating infrastructure deployment** using Terraform
2. **Containerizing applications** with Podman
3. **Managing persistent data** with volumes
4. **Implementing secure networking** between services
5. **Providing comprehensive automation** and documentation

The solution is production-ready with proper error handling, monitoring, and cleanup procedures, making it suitable for real-world deployment scenarios.
