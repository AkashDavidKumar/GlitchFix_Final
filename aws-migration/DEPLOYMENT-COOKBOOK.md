# 🍳 AWS Migration Deployment Cookbook
## Complete Step-by-Step Recipe for Debug Marathon Migration

### 📋 **Prerequisites Checklist**
- [ ] AWS Account with Admin privileges
- [ ] AWS CLI installed and configured
- [ ] Git installed locally
- [ ] GitHub/GitLab account (or private Git server)
- [ ] Local MySQL/XAMPP with your Debug Marathon database
- [ ] EC2 Key Pair created in target region
- [ ] 30-60 minutes of time

---

## 🥘 **Recipe 1: Environment Preparation**

### Step 1.1: Install Required Tools
```bash
# Windows - Install AWS CLI
winget install Amazon.AWSCLI

# Windows - Install Git
winget install Git.Git

# Verify installations
aws --version
git --version
```

### Step 1.2: Configure AWS CLI
```bash
aws configure
# Enter when prompted:
# - AWS Access Key ID: [Your access key]
# - AWS Secret Access Key: [Your secret key] 
# - Default region: us-east-1
# - Default output format: json
```

### Step 1.3: Create EC2 Key Pair
```bash
# Via AWS CLI
aws ec2 create-key-pair --key-name debug-marathon-key --query 'KeyMaterial' --output text > debug-marathon-key.pem

# Or via AWS Console: EC2 > Key Pairs > Create Key Pair
```

### Step 1.4: Set Up Git Repository (Optional)
```bash
# Navigate to your project root (optional - for version control)
cd "c:\Users\AD41934\Downloads\Glitch Fix Final\Giltch"

# Initialize Git repository (if not already done)
git init

# Add all files
git add .
git commit -m "Initial commit - Debug Marathon application"

# Create repository on GitHub/GitLab and push (optional)
# git remote add origin https://github.com/yourusername/debug-marathon.git
# git branch -M main
# git push -u origin main
```

### Step 1.5: Test AWS Connection
```bash
aws sts get-caller-identity
# Should return your AWS account info
```

---

## 🥘 **Recipe 2: Template Preparation**

### Step 2.1: Navigate to Migration Directory
```bash
cd "c:\Users\AD41934\Downloads\Glitch Fix Final\Giltch\aws-migration"
```

### Step 2.2: Get Latest AMI IDs (CRITICAL!)
```batch
# Windows
get-latest-amis.bat

# Linux/Mac
chmod +x get-latest-amis.sh
./get-latest-amis.sh
```

### Step 2.3: Update CloudFormation Template
1. Open `cloudformation-template.yaml` in your editor
2. Find the `Mappings:` section (around line 19)
3. Replace the placeholder AMI IDs with the output from Step 2.2
4. Save the file

### Step 2.4: Validate Template
```bash
aws cloudformation validate-template --template-body file://cloudformation-template.yaml
# Should return: "Parameters": [...] without errors
```

---

## 🥘 **Recipe 3: Database Export**

### Step 3.1: Export Your Local Database
```bash
# Method 1: Direct mysqldump (if MySQL in PATH)
mysqldump -h localhost -u root -p debug_marathon_v3 > database_backup.sql

# Method 2: Via XAMPP phpMyAdmin
# 1. Open http://localhost/phpmyadmin
# 2. Select debug_marathon_v3 database
# 3. Click Export > Go
# 4. Save as database_backup.sql
```

### Step 3.2: Verify Database Export
```bash
# Check file was created and has content
dir database_backup.sql
# File should be > 1KB in size
```

---

## 🥘 **Recipe 4: Infrastructure Deployment**

### Step 4.1: Run Migration Script
```batch
# Windows - Open PowerShell as Administrator
migrate.bat

# Linux/Mac
chmod +x migrate.sh
./migrate.sh
```

### Step 4.2: Enter Required Information When Prompted
- **Database Password**: Enter a strong password (min 8 characters)
- **Key Pair Name**: Enter `debug-marathon-key` (or your key pair name)

### Step 4.3: Monitor Deployment Progress
- Script will show progress for each step
- **Total time**: 15-20 minutes
- Look for "✅" success messages

### Step 4.4: Record Important Outputs
The script will display:
- **Load Balancer URL**: `http://debug-marathon-alb-xxxxxxxxx.us-east-1.elb.amazonaws.com`
- **Database Endpoint**: `debug-marathon-db.xxxxxxxxx.us-east-1.rds.amazonaws.com`
- **S3 Bucket**: `debug-marathon-assets-xxxxxxxxx`

---

## 🥘 **Recipe 5: Application Deployment**

### Step 5.1: Prepare Application Files
```bash
# Navigate to your project directory
cd "c:\Users\AD41934\Downloads\Glitch Fix Final\Giltch"

# Create deployment package
tar -czf debug-marathon-app.tar.gz backend/ frontend/ --exclude="*.pyc" --exclude="__pycache__"
# Or use 7zip on Windows:
# 7z a debug-marathon-app.zip backend\ frontend\ -x!*.pyc -x!__pycache__\
```

### Step 5.2: Upload Application to EC2 Instances
```bash
# Get EC2 instance IPs
aws ec2 describe-instances --filters "Name=tag:aws:autoscaling:groupName,Values=debug-marathon-asg" --query 'Reservations[].Instances[].PublicIpAddress' --output table

# Upload and deploy to each instance (replace XX.XX.XX.XX with actual IP)
scp -i debug-marathon-key.pem debug-marathon-app.tar.gz ec2-user@XX.XX.XX.XX:/tmp/

# SSH to instance and deploy
ssh -i debug-marathon-key.pem ec2-user@XX.XX.XX.XX

# On the instance:
cd /opt/debug-marathon
sudo rm -rf backend frontend  # Clear old files
sudo tar -xzf /tmp/debug-marathon-app.tar.gz -C /opt/debug-marathon/

# Install/update dependencies
cd backend
sudo pip3 install -r requirements.txt

# Copy production database config
sudo cp db_config_production.ini db_config.ini

# Restart services
sudo supervisorctl restart debug-marathon
sudo systemctl reload nginx

# Verify deployment
curl http://localhost/api/health

# Exit SSH session
exit
```

### Step 5.3: Verify All Instances Updated
```bash
# Test load balancer health
curl http://YOUR-LOAD-BALANCER-URL/api/health
# Should return healthy status from all instances
```

---

## 🥘 **Recipe 6: Database Migration**

### Step 6.1: Run Database Migration Script
```bash
# Back on your local machine
cd "c:\Users\AD41934\Downloads\Glitch Fix Final\Giltch\aws-migration"
python migrate_database.py
```

### Step 6.2: Verify Database Migration
- Script will show progress for each table
- Look for "✅ Migration completed successfully!"
- Check row counts match between local and AWS

---

## 🥘 **Recipe 7: Testing & Validation**

### Step 7.1: Test Application Health
```bash
# Test health endpoint
curl http://YOUR-LOAD-BALANCER-URL/api/health
# Should return: {"status":"healthy",...}
```

### Step 7.2: Test Application Access
1. Open browser to Load Balancer URL
2. Should see "Debug Marathon Application" page
3. Test basic functionality

### Step 7.3: Run Load Test (Optional)
```bash
# Install requirements
pip install -r requirements.txt

# Run load test for 350 users
python load_test.py http://YOUR-LOAD-BALANCER-URL 350
```

### Step 7.4: Monitor System
```bash
# Start monitoring dashboard
python monitor.py --interval 30
# Press Ctrl+C to stop
```

---

## 🥘 **Recipe 8: Automated Deployment (Advanced)**

### Step 8.1: Create Deployment Script
```bash
# Create automated deployment script
cat > deploy-to-aws.sh << 'EOF'
#!/bin/bash
# Automated deployment script

echo "🚀 Starting automated deployment..."

# Push latest code
git add .
git commit -m "Auto deployment - $(date)"
git push origin main

# Get instance IPs
INSTANCES=$(aws ec2 describe-instances --filters "Name=tag:aws:autoscaling:groupName,Values=debug-marathon-asg" "Name=instance-state-name,Values=running" --query 'Reservations[].Instances[].PublicIpAddress' --output text)

echo "📡 Deploying to instances: $INSTANCES"

# Deploy to each instance
for INSTANCE in $INSTANCES; do
    echo "📦 Deploying to $INSTANCE..."
    ssh -i debug-marathon-key.pem -o StrictHostKeyChecking=no ec2-user@$INSTANCE << 'REMOTE_EOF'
        cd /opt/debug-marathon
        sudo git pull origin main
        cd backend
        sudo pip3 install -r requirements.txt
        sudo cp db_config_production.ini db_config.ini
        sudo supervisorctl restart debug-marathon
        sudo systemctl reload nginx
REMOTE_EOF
    echo "✅ Deployed to $INSTANCE"
done

# Test deployment
echo "🧪 Testing deployment..."
LB_URL=$(aws cloudformation describe-stacks --stack-name debug-marathon-stack --query 'Stacks[0].Outputs[?OutputKey==`LoadBalancerURL`].OutputValue' --output text)
curl -s "$LB_URL/api/health" | grep -q "healthy" && echo "✅ Deployment successful!" || echo "❌ Deployment failed!"
EOF

chmod +x deploy-to-aws.sh
```

### Step 8.2: Run Automated Deployment
```bash
# Deploy with one command
./deploy-to-aws.sh
```

---

## 🥘 **Recipe 9: Post-Deployment Setup**

### Step 9.1: Configure Domain (Optional)
1. Purchase domain or use existing one
2. Create Route 53 hosted zone
3. Create CNAME record pointing to Load Balancer DNS

### Step 9.2: Setup SSL Certificate (Optional)
```bash
# Request certificate via AWS CLI
aws acm request-certificate --domain-name yourdomain.com --validation-method DNS
```

### Step 9.3: Set Up Monitoring Alerts
1. Go to CloudWatch Console
2. Create alarms for:
   - High CPU usage (>80%)
   - Database connections (>80% of max)
   - Application errors

---

## 🧹 **Cleanup Recipe (If Needed)**

### To Remove Everything:
```bash
# Delete CloudFormation stack (removes all resources)
aws cloudformation delete-stack --stack-name debug-marathon-stack

# Wait for deletion to complete
aws cloudformation wait stack-delete-complete --stack-name debug-marathon-stack
```

---

## 🚨 **Troubleshooting Recipes**

### Problem: "Stack deployment failed"
**Solution:**
```bash
# Check stack events
aws cloudformation describe-stack-events --stack-name debug-marathon-stack

# Common fixes:
# 1. Update AMI mappings
# 2. Check key pair name
# 3. Verify AWS permissions
```

### Problem: "Git deployment failed"
**Solution:**
```bash
# Check Git repository access
ssh -i debug-marathon-key.pem ec2-user@INSTANCE-IP
sudo -u root ssh -T git@github.com  # Test Git access

# Check Git repository status
cd /opt/debug-marathon
sudo git status
sudo git remote -v

# Force update if needed
sudo git reset --hard origin/main
sudo git pull origin main
```

### Problem: "Application not responding"
**Solution:**
```bash
# Check instance status
aws ec2 describe-instances --filters "Name=tag:aws:autoscaling:groupName,Values=debug-marathon-asg"

# SSH to instance and check logs
ssh -i debug-marathon-key.pem ec2-user@INSTANCE-IP
sudo tail -f /var/log/debug-marathon.log
```

### Problem: "Database connection failed"
**Solution:**
```bash
# Check security groups allow port 3306
# Verify database endpoint in config
# Check RDS status in AWS Console
```

---

## ✅ **Success Checklist**

- [ ] Git repository set up and accessible
- [ ] AWS infrastructure deployed successfully
- [ ] Application responds to health check
- [ ] Database migration completed
- [ ] Git-based deployment working
- [ ] Load test passes with 350+ users
- [ ] Monitoring shows healthy metrics
- [ ] Automated deployment script functional
- [ ] Domain and SSL configured (optional)

---

## 💰 **Cost Monitoring**

### Expected Monthly Costs:
- **EC2 Instances (2-6)**: $30-90
- **RDS Database**: $15
- **Load Balancer**: $16
- **Data Transfer**: ~$5
- **With Free Tier**: **$20-50/month**

### Cost Optimization Tips:
1. Use Reserved Instances for 30-50% savings
2. Schedule auto-scaling to reduce instances during low usage
3. Enable database performance insights only when needed
4. Use CloudFront CDN for static assets

---

**🎉 Congratulations! Your Debug Marathon application is now running on AWS with enterprise-grade infrastructure!**