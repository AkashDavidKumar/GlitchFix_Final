# PowerShell deployment script - more reliable than batch
Write-Host "[INFO] Starting deployment process..." -ForegroundColor Green

# Check database backup
if (Test-Path "database_backup.sql") {
    $fileSize = (Get-Item "database_backup.sql").Length
    Write-Host "[INFO] Database backup found ($fileSize bytes)" -ForegroundColor Green
}
else {
    Write-Host "[ERROR] Database backup not found. Run export-database.bat first." -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

# Get AWS region
$region = Read-Host "Enter AWS region (default: us-east-1)"
if ([string]::IsNullOrEmpty($region)) {
    $region = "us-east-1"
}

# Get key pair name
$keyPair = Read-Host "Enter your EC2 Key Pair name"
if ([string]::IsNullOrEmpty($keyPair)) {
    Write-Host "[ERROR] Key pair name is required" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host "[INFO] Deploying CloudFormation stack..." -ForegroundColor Yellow
aws cloudformation create-stack --stack-name debug-marathon --template-body file://cloudformation-template.yaml --parameters ParameterKey=KeyName, ParameterValue=$keyPair --region $region --capabilities CAPABILITY_IAM

if ($LASTEXITCODE -eq 0) {
    Write-Host "[SUCCESS] Deployment started! Check AWS Console for progress." -ForegroundColor Green
}
else {
    Write-Host "[ERROR] Deployment failed. Check AWS CLI configuration." -ForegroundColor Red
}

Read-Host "Press Enter to exit"