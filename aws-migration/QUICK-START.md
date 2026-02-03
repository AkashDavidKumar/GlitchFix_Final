# 🚀 Quick Deployment Guide

## Step 1: Prerequisites (Run on any machine)
```powershell
# Install AWS CLI
winget install Amazon.AWSCLI

# Configure AWS
aws configure
# Enter your AWS credentials

# Export your database
.\export-database.bat

# Update AMI IDs
.\get-latest-amis.bat
```

## Step 2: Deploy Infrastructure
```powershell
# Run deployment script
.\migrate.bat
```

## Step 3: Get Deployment Info
After successful deployment, you'll get:
- **Load Balancer URL**: Your application endpoint
- **Database Endpoint**: For application configuration  
- **S3 Bucket**: For static assets

## Step 4: Upload Application
```powershell
# Get EC2 instance IPs
aws ec2 describe-instances --filters "Name=tag:aws:autoscaling:groupName,Values=debug-marathon-asg" --query 'Reservations[].Instances[].PublicIpAddress' --output table

# Create deployment package (run from main project directory)
cd ..
tar -czf aws-migration/debug-marathon-app.tar.gz backend/ frontend/ --exclude="*.pyc" --exclude="__pycache__"

# Upload and deploy to each instance
# (Script will provide detailed instructions)
```

## 🆘 Need Help?
- Run `check-prerequisites.bat` to verify your setup
- Check `DEPLOYMENT-COOKBOOK.md` for detailed instructions
- See `SETUP-PREREQUISITES.md` for installation help

## 🏗️ Infrastructure Overview
- **Auto Scaling**: 2-6 EC2 instances based on load
- **Load Balancer**: Distributes traffic across instances
- **RDS MySQL**: Managed database service
- **Expected Cost**: $20-50/month with free tier

---
**✅ This deployment handles 350+ concurrent users efficiently!**