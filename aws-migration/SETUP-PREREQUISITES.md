# 🛠️ Prerequisites Setup Guide

## Before You Start Deployment

### 1. Install AWS CLI
```powershell
# Method 1: Using winget (recommended)
winget install Amazon.AWSCLI

# Method 2: Download installer
# Go to: https://awscli.amazonaws.com/AWSCLIV2.msi
# Run the installer
```

### 2. Verify AWS CLI Installation
```powershell
aws --version
# Should show: aws-cli/2.x.x Python/3.x.x Windows/xx
```

### 3. Configure AWS CLI
```powershell
aws configure
# Enter when prompted:
# AWS Access Key ID: [Your access key]
# AWS Secret Access Key: [Your secret key]
# Default region name: us-east-1
# Default output format: json
```

### 4. Test AWS Connection
```powershell
aws sts get-caller-identity
# Should return your AWS account information
```

### 5. Export Your Database
Run this script to export your database:
```powershell
.\export-database.bat
```

### 6. Get Latest AMI IDs
```powershell
.\get-latest-amis.bat
```

### 7. Start Deployment
```powershell
.\migrate.bat
```

## ✅ Quick Check
- [ ] AWS CLI installed and configured
- [ ] Database exported to database_backup.sql
- [ ] AMI IDs updated in CloudFormation template
- [ ] EC2 Key Pair name ready
- [ ] Database password prepared (8+ characters)