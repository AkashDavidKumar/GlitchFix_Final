# 🐧 WSL Deployment Guide for Debug Marathon

## Prerequisites for WSL Environment

### Step 1: Update WSL and Install Required Tools
```bash
# Update package list
sudo apt update && sudo apt upgrade -y

# Install required packages
sudo apt install -y curl unzip python3 git

# Install pip for Python3 (alternative methods if apt fails)
# Method 1: Try apt install first
sudo apt install -y python3-pip

# Method 2: If pip is still not available, try enabling universe repository
sudo add-apt-repository universe
sudo apt update
sudo apt install -y python3-pip

# Method 3: Use Python's built-in ensurepip (recommended if network issues)
python3 -m ensurepip --default-pip --user
export PATH="$HOME/.local/bin:$PATH"
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc

# Method 4: Manual install (if network is working)
# Check if pip3 is available first
pip3 --version

# If all above fail and network works, try manual install:
# curl https://bootstrap.pypa.io/get-pip.py -o get-pip.py
# python3 get-pip.py --user
# rm get-pip.py
# export PATH="$HOME/.local/bin:$PATH"
# source ~/.bashrc

# Verify pip installation
python3 -m pip --version

# Install AWS CLI v2 for Linux
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install
rm -rf aws awscliv2.zip

# Verify installation
aws --version
```

### Step 2: Configure AWS Credentials
```bash
# Configure AWS CLI
aws configure
# Enter your AWS credentials:
# - AWS Access Key ID
# - AWS Secret Access Key  
# - Default region: us-east-1
# - Default output format: json

# Test connection
aws sts get-caller-identity
```

### Step 3: Navigate to Project Directory
```bash
# Navigate to your project (adjust path as needed)
cd /mnt/c/Users/AD41934/Downloads/Glitch\ Fix\ Final/Giltch/aws-migration

# Or if cloned from GitHub:
# git clone https://github.com/Someshwaran01/Final.git
# cd Final/aws-migration
```

## WSL Deployment Process

### Step 1: Check Prerequisites
```bash
# Make scripts executable
chmod +x *.sh

# Run prerequisite check (manual for WSL)
echo "Checking AWS CLI..."
aws --version && echo "✅ AWS CLI installed" || echo "❌ AWS CLI missing"

echo "Checking AWS Configuration..."
aws sts get-caller-identity && echo "✅ AWS configured" || echo "❌ AWS not configured"

echo "Checking CloudFormation template..."
ls cloudformation-template.yaml && echo "✅ Template exists" || echo "❌ Template missing"
```

### Step 2: Export Database (if running from database machine)
```bash
# Export database using Linux script
./export-database.sh

# Or manually export if above fails:
# mysqldump -h localhost -u root -p debug_marathon_v3 > database_backup.sql

# Verify backup
ls -la database_backup.sql
```

### Step 3: Update AMI IDs
```bash
# Get latest AMI IDs
./get-latest-amis.sh

# This will show you the AMI IDs to update in the CloudFormation template
```

### Step 4: Deploy Infrastructure
```bash
# Run main deployment script
./migrate.sh

# Follow the prompts to enter:
# - Database password (8+ characters)
# - EC2 Key Pair name
```

### Step 5: Monitor Deployment
```bash
# Watch CloudFormation stack progress
aws cloudformation describe-stacks --stack-name debug-marathon-stack --query 'Stacks[0].StackStatus'

# Or use the monitor script
python3 monitor.py --interval 30
```

## Post-Deployment Steps

### Get Deployment Information
```bash
# Get Load Balancer URL
aws cloudformation describe-stacks --stack-name debug-marathon-stack --query 'Stacks[0].Outputs[?OutputKey==`LoadBalancerURL`].OutputValue' --output text

# Get Database Endpoint
aws cloudformation describe-stacks --stack-name debug-marathon-stack --query 'Stacks[0].Outputs[?OutputKey==`DatabaseEndpoint`].OutputValue' --output text

# Get EC2 Instance IPs
aws ec2 describe-instances --filters "Name=tag:aws:autoscaling:groupName,Values=debug-marathon-asg" --query 'Reservations[].Instances[].PublicIpAddress' --output table
```

### Upload Application Files
```bash
# Create deployment package from WSL
cd ..
tar -czf aws-migration/debug-marathon-app.tar.gz backend/ frontend/ --exclude="*.pyc" --exclude="__pycache__"

# Get EC2 instance IPs (from previous command)
INSTANCE_IP="YOUR_INSTANCE_IP_HERE"

# Upload to each instance
scp -i debug-marathon-key.pem aws-migration/debug-marathon-app.tar.gz ec2-user@$INSTANCE_IP:/tmp/

# SSH and deploy
ssh -i debug-marathon-key.pem ec2-user@$INSTANCE_IP << 'EOF'
cd /opt/debug-marathon
sudo rm -rf backend frontend
sudo tar -xzf /tmp/debug-marathon-app.tar.gz -C /opt/debug-marathon/
cd backend
sudo pip3 install -r requirements.txt
sudo cp db_config_production.ini db_config.ini
sudo supervisorctl restart debug-marathon
sudo systemctl reload nginx
curl http://localhost/api/health
EOF
```

## WSL-Specific Notes

### File Path Conversions
```bash
# Windows path: C:\Users\AD41934\Downloads\...
# WSL path: /mnt/c/Users/AD41934/Downloads/...

# Access Windows files from WSL
cd /mnt/c/Users/AD41934/Downloads/Glitch\ Fix\ Final/Giltch/
```

### Database Export from WSL
```bash
# If MySQL is on Windows, you may need to export from Windows first:
# 1. Run export-database.bat from Windows PowerShell
# 2. Copy the file to WSL: cp /mnt/c/path/to/database_backup.sql ./
```

### Permissions
```bash
# Make all scripts executable
chmod +x *.sh

# Fix line endings if needed (Windows CRLF to Linux LF)
dos2unix *.sh
```

## Load Testing from WSL
```bash
# Install Python requirements
pip3 install -r requirements.txt

# Run load test
python3 load_test.py http://YOUR-LOAD-BALANCER-URL 350
```

## Troubleshooting

### Common WSL Issues
```bash
# If python3-pip is not available AND network issues prevent manual install
# First, try fixing WSL networking:
sudo apt update
sudo apt install -y python3-dev python3-venv

# Method 1: Fix WSL networking (if curl fails)
# Add Google DNS to resolve host issues
echo "nameserver 8.8.8.8" | sudo tee -a /etc/resolv.conf
echo "nameserver 8.8.4.4" | sudo tee -a /etc/resolv.conf

# Test network connectivity
ping -c 3 google.com

# Method 2: If networking still fails, try alternative package manager
# Sometimes python3-pip is in universe repository
sudo add-apt-repository universe
sudo apt update
sudo apt install -y python3-pip

# Method 3: Install via get-pip.py (after fixing network)
curl https://bootstrap.pypa.io/get-pip.py -o get-pip.py
python3 get-pip.py --user
rm get-pip.py
export PATH="$HOME/.local/bin:$PATH"

# Method 4: Use ensurepip (built into Python 3.4+)
python3 -m ensurepip --default-pip --user
export PATH="$HOME/.local/bin:$PATH"

# Reload shell environment
source ~/.bashrc

# If AWS CLI installation fails
sudo apt remove awscli
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip && sudo ./aws/install --update

# If script permissions are denied
chmod +x *.sh
dos2unix *.sh

# If database export fails
# Export manually from Windows, then copy to WSL
cp /mnt/c/path/to/database_backup.sql ./
```

### Verify Deployment Success
```bash
# Test application health
curl http://YOUR-LOAD-BALANCER-URL/api/health

# Should return: {"status":"healthy",...}
```

## Summary Commands for WSL Deployment
```bash
# Quick deployment sequence
sudo apt update && sudo apt install -y curl unzip python3 git

# Try installing pip via apt first
sudo apt install -y python3-pip

# If pip install failed, install manually:
# curl https://bootstrap.pypa.io/get-pip.py -o get-pip.py
# python3 get-pip.py --user
# rm get-pip.py
# export PATH="$HOME/.local/bin:$PATH"
# source ~/.bashrc

# Install AWS CLI
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip" && unzip awscliv2.zip && sudo ./aws/install

# Configure and deploy
aws configure
cd /mnt/c/Users/AD41934/Downloads/Glitch\ Fix\ Final/Giltch/aws-migration
chmod +x *.sh
./export-database.sh
./get-latest-amis.sh
./migrate.sh
```

---
**🐧 WSL Deployment Complete! Your Debug Marathon app is now running on AWS with Linux-style deployment.**