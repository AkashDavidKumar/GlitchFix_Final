@echo off
REM Script to get latest Amazon Linux 2023 AMI IDs for different regions (Windows)

echo Getting latest Amazon Linux 2023 AMI IDs...
echo ==========================================

set regions=us-east-1 us-west-2 us-east-2 eu-west-1 ap-southeast-1

echo Replace the AMI mappings in cloudformation-template.yaml with these values:
echo.
echo Mappings:
echo   RegionMap:

for %%r in (%regions%) do (
    echo Checking region: %%r
    
    REM Get latest Amazon Linux 2023 AMI ID
    for /f "tokens=*" %%i in ('aws ec2 describe-images --region %%r --owners amazon --filters "Name=name,Values=al2023-ami-2023*" "Name=architecture,Values=x86_64" "Name=virtualization-type,Values=hvm" --query "Images | sort_by(@, &CreationDate) | [-1].ImageId" --output text 2^>nul') do (
        if not "%%i"=="None" if not "%%i"=="" (
            echo     %%r:
            echo       AMI: %%i
        ) else (
            echo     %%r:
            echo       AMI: ami-placeholder-%%r  # Failed to retrieve, update manually
        )
    )
)

echo.
echo Copy and paste the above mapping section into your CloudFormation template.
echo Note: You need AWS CLI configured with appropriate permissions.
pause