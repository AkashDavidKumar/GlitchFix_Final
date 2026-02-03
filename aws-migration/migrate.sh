#!/bin/bash

# AWS Migration Script for Debug Marathon Application
# Optimized for 350+ concurrent users with minimal cost

set -e

# Configuration
STACK_NAME="debug-marathon-stack"
REGION="us-east-1"  # Free tier friendly region
S3_BUCKET_PREFIX="debug-marathon-assets"
DB_PASSWORD=""
KEY_PAIR_NAME=""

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

# Function to check if AWS CLI is installed
check_aws_cli() {
    if ! command -v aws &> /dev/null; then
        print_error "AWS CLI is not installed. Please install it first."
        echo "Installation instructions: https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html"
        exit 1
    fi
    
    if ! aws sts get-caller-identity &> /dev/null; then
        print_error "AWS CLI is not configured. Please run 'aws configure' first."
        exit 1
    fi
    
    print_status "AWS CLI is configured and ready"
}

# Function to check prerequisites
check_prerequisites() {
    print_status "Checking prerequisites..."
    
    # Check AWS CLI
    check_aws_cli
    
    # Check if CloudFormation template exists
    if [ ! -f "cloudformation-template.yaml" ]; then
        print_error "CloudFormation template not found!"
        exit 1
    fi
    
    # Get user inputs
    if [ -z "$DB_PASSWORD" ]; then
        echo -n "Enter database password (minimum 8 characters): "
        read -s DB_PASSWORD
        echo
    fi
    
    if [ -z "$KEY_PAIR_NAME" ]; then
        echo -n "Enter EC2 Key Pair name (create one in AWS Console if needed): "
        read KEY_PAIR_NAME
    fi
    
    print_status "Prerequisites check completed"
}

# Function to export local database
export_database() {
    print_status "Exporting local MySQL database..."
    
    if [ -f "database_backup.sql" ]; then
        print_warning "Database backup already exists. Skipping export."
        return
    fi
    
    # Try to export from local MySQL
    if command -v mysqldump &> /dev/null; then
        print_status "Attempting to export database..."
        # Try common XAMPP configurations
        for host in "localhost" "127.0.0.1"; do
            for user in "root" ""; do
                if mysqldump -h "$host" -u "$user" debug_marathon_v3 > database_backup.sql 2>/dev/null; then
                    print_status "Database exported successfully"
                    return
                fi
            done
        done
        print_error "Could not export database automatically. Please export manually:"
        echo "mysqldump -h localhost -u root -p debug_marathon_v3 > database_backup.sql"
        exit 1
    else
        print_error "mysqldump not found. Please install MySQL client or export database manually."
        exit 1
    fi
}

# Function to deploy infrastructure
deploy_infrastructure() {
    print_status "Deploying AWS infrastructure..."
    
    aws cloudformation deploy \
        --template-file cloudformation-template.yaml \
        --stack-name $STACK_NAME \
        --parameter-overrides \
            DBPassword=$DB_PASSWORD \
            KeyPairName=$KEY_PAIR_NAME \
        --capabilities CAPABILITY_IAM \
        --region $REGION
    
    if [ $? -eq 0 ]; then
        print_status "Infrastructure deployed successfully!"
    else
        print_error "Infrastructure deployment failed!"
        exit 1
    fi
}

# Function to get stack outputs
get_stack_outputs() {
    print_status "Getting stack outputs..."
    
    DB_ENDPOINT=$(aws cloudformation describe-stacks \
        --stack-name $STACK_NAME \
        --region $REGION \
        --query 'Stacks[0].Outputs[?OutputKey==`DatabaseEndpoint`].OutputValue' \
        --output text)
    
    LOAD_BALANCER_URL=$(aws cloudformation describe-stacks \
        --stack-name $STACK_NAME \
        --region $REGION \
        --query 'Stacks[0].Outputs[?OutputKey==`LoadBalancerURL`].OutputValue' \
        --output text)
    
    S3_BUCKET=$(aws cloudformation describe-stacks \
        --stack-name $STACK_NAME \
        --region $REGION \
        --query 'Stacks[0].Outputs[?OutputKey==`S3BucketName`].OutputValue' \
        --output text)
    
    print_status "Database Endpoint: $DB_ENDPOINT"
    print_status "Load Balancer URL: $LOAD_BALANCER_URL"
    print_status "S3 Bucket: $S3_BUCKET"
}

# Function to upload static assets to S3
upload_static_assets() {
    print_status "Uploading static assets to S3..."
    
    if [ -d "../frontend" ]; then
        aws s3 sync ../frontend s3://$S3_BUCKET/ --region $REGION
        print_status "Static assets uploaded successfully"
    else
        print_warning "Frontend directory not found. Skipping static asset upload."
    fi
}

# Function to import database
import_database() {
    print_status "Importing database to AWS RDS..."
    
    if [ ! -f "database_backup.sql" ]; then
        print_warning "Database backup not found. Please import manually later."
        return
    fi
    
    # Wait for database to be available
    print_status "Waiting for database to be available..."
    aws rds wait db-instance-available --db-instance-identifier debug-marathon-db --region $REGION
    
    # Import database
    mysql -h $DB_ENDPOINT -u admin -p$DB_PASSWORD debug_marathon_v3 < database_backup.sql
    
    if [ $? -eq 0 ]; then
        print_status "Database imported successfully!"
    else
        print_error "Database import failed. You may need to import manually."
    fi
}

# Function to create production configuration files
create_production_config() {
    print_status "Creating production configuration files..."
    
    # Create production database config
    cat > ../backend/db_config_production.ini << EOF
[mysql]
host = $DB_ENDPOINT
port = 3306
database = debug_marathon_v3
user = admin
password = $DB_PASSWORD
charset = utf8mb4
collation = utf8mb4_unicode_ci
pool_size = 30
pool_name = debug_marathon_pool
EOF
    
    # Create deployment script for EC2 instances
    cat > deploy_application.sh << 'EOF'
#!/bin/bash
# Application deployment script for EC2 instances

set -e

# Update system
sudo yum update -y

# Install required packages
sudo yum install -y python3 python3-pip git nginx mysql

# Clone/update application
cd /opt
if [ -d "debug-marathon" ]; then
    cd debug-marathon
    git pull
else
    # Replace with your actual repository URL
    git clone https://github.com/yourusername/debug-marathon.git
    cd debug-marathon
fi

# Install Python dependencies
cd backend
sudo pip3 install -r requirements.txt

# Configure application
sudo cp db_config_production.ini db_config.ini

# Configure Nginx
sudo tee /etc/nginx/conf.d/debug-marathon.conf > /dev/null << 'NGINX_EOF'
server {
    listen 80;
    server_name _;
    client_max_body_size 50M;
    
    # Serve static files directly
    location /static/ {
        alias /opt/debug-marathon/frontend/;
        expires 1y;
        add_header Cache-Control "public, immutable";
    }
    
    # WebSocket support
    location /socket.io/ {
        proxy_pass http://127.0.0.1:5000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
    
    # API endpoints
    location /api/ {
        proxy_pass http://127.0.0.1:5000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
    
    # Default location
    location / {
        proxy_pass http://127.0.0.1:5000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
NGINX_EOF

# Remove default nginx config
sudo rm -f /etc/nginx/conf.d/default.conf

# Start and enable nginx
sudo systemctl enable nginx
sudo systemctl restart nginx

# Create systemd service for the application
sudo tee /etc/systemd/system/debug-marathon.service > /dev/null << 'SERVICE_EOF'
[Unit]
Description=Debug Marathon Flask Application
After=network.target

[Service]
Type=forking
User=root
WorkingDirectory=/opt/debug-marathon/backend
ExecStart=/usr/local/bin/gunicorn --daemon --bind 127.0.0.1:5000 --workers 4 --worker-class eventlet app:app
ExecReload=/bin/kill -s HUP $MAINPID
Restart=always

[Install]
WantedBy=multi-user.target
SERVICE_EOF

# Start and enable the application service
sudo systemctl daemon-reload
sudo systemctl enable debug-marathon
sudo systemctl start debug-marathon

echo "Application deployed successfully!"
EOF
    
    chmod +x deploy_application.sh
    
    print_status "Production configuration files created"
}

# Function to display final instructions
display_final_instructions() {
    print_status "Migration completed successfully!"
    echo
    echo "=================================================="
    echo "         MIGRATION SUMMARY"
    echo "=================================================="
    echo "Application URL: $LOAD_BALANCER_URL"
    echo "Database Endpoint: $DB_ENDPOINT"
    echo "S3 Bucket: $S3_BUCKET"
    echo
    echo "Next Steps:"
    echo "1. Update your application configuration to use the production database"
    echo "2. Deploy your application code to the EC2 instances"
    echo "3. Test the application thoroughly"
    echo "4. Configure domain name and SSL certificate (optional)"
    echo
    echo "Cost Optimization Notes:"
    echo "- Using t3.micro instances (Free Tier eligible)"
    echo "- Auto Scaling configured for 2-6 instances"
    echo "- Database uses minimal configuration"
    echo "- Estimated monthly cost: $20-50 for 350+ users"
    echo
    echo "Monitoring:"
    echo "- CloudWatch logs are enabled"
    echo "- Auto Scaling will handle traffic spikes"
    echo "- Health checks ensure high availability"
    echo "=================================================="
}

# Main execution
main() {
    print_status "Starting AWS migration for Debug Marathon Application"
    print_status "Optimized for 350+ concurrent users with minimal cost"
    echo
    
    check_prerequisites
    export_database
    deploy_infrastructure
    get_stack_outputs
    upload_static_assets
    create_production_config
    import_database
    display_final_instructions
}

# Run main function
main "$@"