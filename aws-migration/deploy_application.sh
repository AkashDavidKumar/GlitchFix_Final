#!/bin/bash

# Application deployment and update script for AWS EC2 instances
# This script should be run on each EC2 instance

set -e

# Configuration
APP_DIR="/opt/debug-marathon"
BACKEND_DIR="$APP_DIR/backend"
SERVICE_NAME="debug-marathon"
NGINX_CONFIG="/etc/nginx/conf.d/debug-marathon.conf"

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to install system dependencies
install_dependencies() {
    print_status "Installing system dependencies..."
    
    # Update system
    sudo yum update -y
    
    # Install required packages
    sudo yum install -y python3 python3-pip git nginx mysql-client
    
    # Install supervisord for process management
    sudo yum install -y supervisor
    sudo systemctl enable supervisord
    sudo systemctl start supervisord
    
    print_status "System dependencies installed"
}

# Function to setup application directory
setup_application() {
    print_status "Setting up application..."
    
    # Create application directory
    sudo mkdir -p $APP_DIR
    sudo chown ec2-user:ec2-user $APP_DIR
    
    # Copy application files (assuming they're uploaded to /tmp)
    if [ -d "/tmp/debug-marathon" ]; then
        cp -r /tmp/debug-marathon/* $APP_DIR/
    else
        print_warning "Application files not found in /tmp. Please upload them first."
    fi
    
    # Install Python dependencies
    cd $BACKEND_DIR
    sudo pip3 install -r requirements.txt
    
    # Set proper permissions
    sudo chown -R ec2-user:ec2-user $APP_DIR
    sudo chmod +x $BACKEND_DIR/app.py
    
    print_status "Application setup completed"
}

# Function to configure Nginx
configure_nginx() {
    print_status "Configuring Nginx..."
    
    sudo tee $NGINX_CONFIG > /dev/null << 'EOF'
upstream app_servers {
    server 127.0.0.1:5000;
    server 127.0.0.1:5001;
    server 127.0.0.1:5002;
    server 127.0.0.1:5003;
}

server {
    listen 80;
    server_name _;
    client_max_body_size 50M;
    
    # Security headers
    add_header X-Frame-Options DENY;
    add_header X-Content-Type-Options nosniff;
    add_header X-XSS-Protection "1; mode=block";
    
    # Gzip compression
    gzip on;
    gzip_vary on;
    gzip_min_length 1000;
    gzip_types text/plain text/css application/json application/javascript text/xml application/xml application/xml+rss text/javascript;
    
    # Serve static files directly
    location /static/ {
        alias /opt/debug-marathon/frontend/;
        expires 1y;
        add_header Cache-Control "public, immutable";
        try_files $uri $uri/ =404;
    }
    
    # Health check endpoint
    location /api/health {
        proxy_pass http://app_servers;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_connect_timeout 5s;
        proxy_send_timeout 5s;
        proxy_read_timeout 5s;
    }
    
    # WebSocket support for Socket.IO
    location /socket.io/ {
        proxy_pass http://app_servers;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_buffering off;
    }
    
    # API endpoints
    location /api/ {
        proxy_pass http://app_servers;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_connect_timeout 30s;
        proxy_send_timeout 30s;
        proxy_read_timeout 30s;
    }
    
    # Default location for HTML pages
    location / {
        proxy_pass http://app_servers;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
EOF
    
    # Remove default nginx config
    sudo rm -f /etc/nginx/conf.d/default.conf
    
    # Test nginx configuration
    sudo nginx -t
    
    # Start and enable nginx
    sudo systemctl enable nginx
    sudo systemctl restart nginx
    
    print_status "Nginx configured and started"
}

# Function to configure supervisor for application management
configure_supervisor() {
    print_status "Configuring Supervisor..."
    
    sudo tee /etc/supervisord.d/debug-marathon.ini > /dev/null << EOF
[program:debug-marathon-5000]
command=gunicorn --bind 127.0.0.1:5000 --worker-class eventlet --workers 1 --timeout 120 app:app
directory=$BACKEND_DIR
user=ec2-user
autostart=true
autorestart=true
redirect_stderr=true
stdout_logfile=/var/log/debug-marathon-5000.log
stderr_logfile=/var/log/debug-marathon-5000.error.log

[program:debug-marathon-5001]
command=gunicorn --bind 127.0.0.1:5001 --worker-class eventlet --workers 1 --timeout 120 app:app
directory=$BACKEND_DIR
user=ec2-user
autostart=true
autorestart=true
redirect_stderr=true
stdout_logfile=/var/log/debug-marathon-5001.log
stderr_logfile=/var/log/debug-marathon-5001.error.log

[program:debug-marathon-5002]
command=gunicorn --bind 127.0.0.1:5002 --worker-class eventlet --workers 1 --timeout 120 app:app
directory=$BACKEND_DIR
user=ec2-user
autostart=true
autorestart=true
redirect_stderr=true
stdout_logfile=/var/log/debug-marathon-5002.log
stderr_logfile=/var/log/debug-marathon-5002.error.log

[program:debug-marathon-5003]
command=gunicorn --bind 127.0.0.1:5003 --worker-class eventlet --workers 1 --timeout 120 app:app
directory=$BACKEND_DIR
user=ec2-user
autostart=true
autorestart=true
redirect_stderr=true
stdout_logfile=/var/log/debug-marathon-5003.log
stderr_logfile=/var/log/debug-marathon-5003.error.log

[group:debug-marathon]
programs=debug-marathon-5000,debug-marathon-5001,debug-marathon-5002,debug-marathon-5003
EOF
    
    # Reload supervisor configuration
    sudo supervisorctl reread
    sudo supervisorctl update
    
    # Start the application
    sudo supervisorctl start debug-marathon:*
    
    print_status "Supervisor configured and application started"
}

# Function to setup monitoring
setup_monitoring() {
    print_status "Setting up monitoring..."
    
    # Install CloudWatch agent
    wget -q https://s3.amazonaws.com/amazoncloudwatch-agent/amazon_linux/amd64/latest/amazon-cloudwatch-agent.rpm
    sudo rpm -U ./amazon-cloudwatch-agent.rpm
    
    # Configure CloudWatch agent
    sudo tee /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json > /dev/null << 'EOF'
{
    "metrics": {
        "namespace": "DebugMarathon",
        "metrics_collected": {
            "cpu": {
                "measurement": ["cpu_usage_idle", "cpu_usage_iowait", "cpu_usage_user", "cpu_usage_system"],
                "metrics_collection_interval": 60
            },
            "disk": {
                "measurement": ["used_percent"],
                "metrics_collection_interval": 60,
                "resources": ["*"]
            },
            "mem": {
                "measurement": ["mem_used_percent"],
                "metrics_collection_interval": 60
            }
        }
    },
    "logs": {
        "logs_collected": {
            "files": {
                "collect_list": [
                    {
                        "file_path": "/var/log/debug-marathon*.log",
                        "log_group_name": "/aws/ec2/debug-marathon",
                        "log_stream_name": "{instance_id}/application"
                    },
                    {
                        "file_path": "/var/log/nginx/access.log",
                        "log_group_name": "/aws/ec2/debug-marathon",
                        "log_stream_name": "{instance_id}/nginx-access"
                    },
                    {
                        "file_path": "/var/log/nginx/error.log",
                        "log_group_name": "/aws/ec2/debug-marathon",
                        "log_stream_name": "{instance_id}/nginx-error"
                    }
                ]
            }
        }
    }
}
EOF
    
    # Start CloudWatch agent
    sudo systemctl enable amazon-cloudwatch-agent
    sudo systemctl start amazon-cloudwatch-agent
    
    print_status "Monitoring setup completed"
}

# Function to test the deployment
test_deployment() {
    print_status "Testing deployment..."
    
    # Wait for services to start
    sleep 10
    
    # Test health endpoint
    if curl -s http://localhost/api/health | grep -q "healthy"; then
        print_status "Health check passed"
    else
        print_error "Health check failed"
        return 1
    fi
    
    # Test static file serving
    if curl -s http://localhost/ | grep -q "html"; then
        print_status "Static file serving works"
    else
        print_warning "Static file serving may have issues"
    fi
    
    # Check service status
    sudo supervisorctl status debug-marathon:*
    sudo systemctl status nginx
    
    print_status "Deployment test completed"
}

# Main execution
main() {
    print_status "Starting deployment process..."
    
    install_dependencies
    setup_application
    configure_nginx
    configure_supervisor
    setup_monitoring
    test_deployment
    
    print_status "Deployment completed successfully!"
    print_status "Application is running on multiple ports (5000-5003) behind Nginx"
    print_status "Check logs: sudo supervisorctl tail -f debug-marathon:debug-marathon-5000"
}

# Check if running as root
if [ "$EUID" -eq 0 ]; then
    print_error "Don't run this script as root. Run as ec2-user."
    exit 1
fi

# Run main function
main "$@"