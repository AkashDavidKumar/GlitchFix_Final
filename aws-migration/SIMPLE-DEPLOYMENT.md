# 🚀 Simple Deployment Guide - Debug Marathon to AWS
**For Beginners - One File, All Steps**

## 📋 **What You'll Get**
- Your Debug Marathon app running on AWS
- Auto-scaling for 350+ users
- Cost: $20-50/month
- Load balancer + managed database

---

## **Step 1: Install Requirements** ⚙️

### Windows:
```powershell
# Install AWS CLI
winget install Amazon.AWSCLI

# Verify installation
aws --version
```

### WSL/Linux:
```bash
# Update system
sudo apt update && sudo apt install -y curl unzip python3 git

# Install pip
python3 -m ensurepip --default-pip --user
export PATH="$HOME/.local/bin:$PATH"

# Install AWS CLI
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip && sudo ./aws/install && rm -rf aws awscliv2.zip
```

---

## **Step 2: Configure AWS** 🔑

```powershell
# Configure your AWS credentials
aws configure
```

**Enter when prompted:**
- **AWS Access Key ID**: `[Your access key]`
- **AWS Secret Access Key**: `[Your secret key]`
- **Default region**: `us-east-1`
- **Default output format**: `json`

**Test it works:**
```powershell
aws sts get-caller-identity
```
*Should return your AWS account info*

---

## **Step 3: Get the Code** 📁

```powershell
# Download the deployment code
git clone https://github.com/Someshwaran01/Final.git
cd Final/aws-migration
```

---

## **Step 4: Export Your Database** 💾

### Method A: Find Your Database Name
```powershell
.\find-database.bat
```
*This shows all your databases - find the one with "marathon" or "debug" in the name*

### Method B: Export Database
**Option 1:** Use the script (edit with your actual database name)
```powershell
# Edit export-database.bat and change this line:
# set DB_NAME=debug_marathon_v3
# to your actual database name, then run:
.\export-database.bat
```

**Option 2:** Manual export via phpMyAdmin
1. Go to `http://localhost/phpmyadmin`
2. Select your database
3. Click **Export** → **Go**
4. Save as `database_backup.sql` in current folder

**Verify:** File `database_backup.sql` should be created and be larger than 0 bytes

---

## **Step 5: Deploy to AWS** 🚀

```powershell
# Run the deployment script
.\migrate.bat
```

**You'll be prompted for:**
1. **Database password**: Enter a strong password (8+ characters)
2. **EC2 Key Pair name**: Enter a name like `debug-marathon-key`

**⏰ Wait Time:** 15-20 minutes for complete deployment

---

## **Step 6: Get Your Application URL** 🌐

After deployment completes, you'll see:
- **✅ Load Balancer URL**: `http://debug-marathon-alb-xxxxxxxxx.us-east-1.elb.amazonaws.com`
- **✅ Database Endpoint**: For your app configuration
- **✅ S3 Bucket**: For static files

**Save the Load Balancer URL - this is your live application!**

---

## **Step 7: Upload Your Application** 📤

### Get EC2 Instance IPs:
```powershell
aws ec2 describe-instances --filters "Name=tag:aws:autoscaling:groupName,Values=debug-marathon-asg" --query 'Reservations[].Instances[].PublicIpAddress' --output table
```

### Create Application Package:
```powershell
# Go back to main project folder
cd ..

# Create deployment package
tar -czf aws-migration/debug-marathon-app.tar.gz backend/ frontend/ --exclude="*.pyc" --exclude="__pycache__"

# Or use 7zip on Windows:
7z a aws-migration/debug-marathon-app.zip backend\ frontend\ -x!*.pyc -x!__pycache__\
```

### Upload to Each EC2 Instance:
```powershell
# Replace XX.XX.XX.XX with actual instance IP from above command
scp -i debug-marathon-key.pem aws-migration/debug-marathon-app.tar.gz ec2-user@XX.XX.XX.XX:/tmp/

# SSH and deploy
ssh -i debug-marathon-key.pem ec2-user@XX.XX.XX.XX
```

**On the EC2 instance, run:**
```bash
cd /opt/debug-marathon
sudo rm -rf backend frontend
sudo tar -xzf /tmp/debug-marathon-app.tar.gz -C /opt/debug-marathon/
cd backend
sudo pip3 install -r requirements.txt
sudo cp db_config_production.ini db_config.ini
sudo supervisorctl restart debug-marathon
sudo systemctl reload nginx
curl http://localhost/api/health
exit
```

**Repeat for all EC2 instances**

---

## **Step 8: Test Your Deployment** ✅

```powershell
# Test application health
curl http://YOUR-LOAD-BALANCER-URL/api/health
```

**Should return:** `{"status":"healthy",...}`

**Open in browser:** Your Load Balancer URL should show your application!

---

## **🆘 If Something Goes Wrong**

### Database Export Failed?
```powershell
.\find-database.bat  # Find correct database name
# Edit export-database.bat with correct name
.\export-database.bat
```

### AWS Deployment Failed?
```powershell
# Check prerequisites
.\check-prerequisites.bat

# Update AMI IDs
.\get-latest-amis.bat

# Try deployment again
.\migrate.bat
```

### Can't Connect to Application?
- Wait 5-10 minutes for instances to fully start
- Check AWS Console: EC2 → Auto Scaling Groups
- Ensure all instances are "InService"

---

## **💰 What You're Paying For**
- **EC2 Instances**: 2-6 instances ($30-90/month)
- **RDS Database**: Managed MySQL ($15/month)
- **Load Balancer**: High availability ($16/month)
- **Total with Free Tier**: $20-50/month

---

## **🎯 Summary Commands (Copy & Paste)**

```powershell
# Complete deployment sequence
winget install Amazon.AWSCLI
aws configure
git clone https://github.com/Someshwaran01/Final.git
cd Final/aws-migration
.\find-database.bat
.\export-database.bat
.\migrate.bat
# Wait for deployment to complete, then upload your application
```

---

## **✅ Success Checklist**
- [ ] AWS CLI installed and configured
- [ ] Database exported successfully (file > 0 bytes)
- [ ] AWS deployment completed without errors
- [ ] Load Balancer URL received
- [ ] Application files uploaded to all EC2 instances
- [ ] Health check returns "healthy"
- [ ] Application loads in browser

---

**🎉 Congratulations! Your Debug Marathon app is now live on AWS and ready for 350+ concurrent users!**