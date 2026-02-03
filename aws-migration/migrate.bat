@echo off
REM AWS Migration Script for Debug Marathon Application (Windows)
REM Optimized for 350+ concurrent users with minimal cost

echo Starting AWS migration for Debug Marathon Application
echo Optimized for 350+ concurrent users with minimal cost
echo.

REM Configuration
set STACK_NAME=debug-marathon-stack
set REGION=us-east-1
set S3_BUCKET_PREFIX=debug-marathon-assets

REM Check prerequisites first
echo [INFO] Checking prerequisites...
call check-prerequisites.bat
if %errorlevel% neq 0 goto :prereq_failed
goto :prereq_ok

:prereq_failed
echo [ERROR] Prerequisites check failed. Please fix the issues and try again.
pause
exit /b 1

:prereq_ok

REM Check if AWS CLI is installed
aws --version >nul 2>&1
if %errorlevel% neq 0 goto :aws_cli_missing
goto :aws_cli_ok

:aws_cli_missing
echo [ERROR] AWS CLI is not installed. Please install it first.
echo Installation: winget install Amazon.AWSCLI
pause
exit /b 1

:aws_cli_ok

REM Check if AWS CLI is configured
aws sts get-caller-identity >nul 2>&1
if %errorlevel% neq 0 goto :aws_config_missing
goto :aws_config_ok

:aws_config_missing
echo [ERROR] AWS CLI is not configured. Please run 'aws configure' first.
pause
exit /b 1

:aws_config_ok

echo [INFO] AWS CLI is configured and ready

REM Get user inputs
set /p DB_PASSWORD="Enter database password (minimum 8 characters): "
set /p KEY_PAIR_NAME="Enter EC2 Key Pair name (create one in AWS Console if needed): "

REM Export local database
echo [INFO] Checking database backup...
if not exist "database_backup.sql" goto :db_not_found

echo [INFO] Database backup file exists
dir database_backup.sql | find "database_backup.sql"
goto :db_check_done

:db_not_found
echo [ERROR] Database backup not found. Please run: export-database.bat
pause
exit /b 1

:db_check_done

REM Deploy infrastructure
echo [INFO] Deploying AWS infrastructure...
aws cloudformation deploy ^
    --template-file cloudformation-template.yaml ^
    --stack-name %STACK_NAME% ^
    --parameter-overrides DBPassword=%DB_PASSWORD% KeyPairName=%KEY_PAIR_NAME% ^
    --capabilities CAPABILITY_IAM ^
    --region %REGION%

if %errorlevel% neq 0 goto :deploy_failed
goto :deploy_ok

:deploy_failed
echo [ERROR] Infrastructure deployment failed!
pause
exit /b 1

:deploy_ok

echo [INFO] Infrastructure deployed successfully!

REM Get stack outputs
echo [INFO] Getting stack outputs...
for /f "tokens=*" %%i in ('aws cloudformation describe-stacks --stack-name %STACK_NAME% --region %REGION% --query "Stacks[0].Outputs[?OutputKey==`DatabaseEndpoint`].OutputValue" --output text') do set DB_ENDPOINT=%%i
for /f "tokens=*" %%i in ('aws cloudformation describe-stacks --stack-name %STACK_NAME% --region %REGION% --query "Stacks[0].Outputs[?OutputKey==`LoadBalancerURL`].OutputValue" --output text') do set LOAD_BALANCER_URL=%%i
for /f "tokens=*" %%i in ('aws cloudformation describe-stacks --stack-name %STACK_NAME% --region %REGION% --query "Stacks[0].Outputs[?OutputKey==`S3BucketName`].OutputValue" --output text') do set S3_BUCKET=%%i

echo [INFO] Database Endpoint: %DB_ENDPOINT%
echo [INFO] Load Balancer URL: %LOAD_BALANCER_URL%
echo [INFO] S3 Bucket: %S3_BUCKET%

REM Upload static assets to S3
echo [INFO] Uploading static assets to S3...
if exist "..\frontend" goto :upload_assets
echo [WARNING] Frontend directory not found. Skipping static asset upload.
goto :assets_done

:upload_assets
aws s3 sync ..\frontend s3://%S3_BUCKET%/ --region %REGION%
echo [INFO] Static assets uploaded successfully

:assets_done

REM Create production configuration files
echo [INFO] Creating production configuration files...

REM Create production database config
echo [mysql] > ..\backend\db_config_production.ini
echo host = %DB_ENDPOINT% >> ..\backend\db_config_production.ini
echo port = 3306 >> ..\backend\db_config_production.ini
echo database = debug_marathon_v3 >> ..\backend\db_config_production.ini
echo user = admin >> ..\backend\db_config_production.ini
echo password = %DB_PASSWORD% >> ..\backend\db_config_production.ini
echo charset = utf8mb4 >> ..\backend\db_config_production.ini
echo collation = utf8mb4_unicode_ci >> ..\backend\db_config_production.ini
echo pool_size = 30 >> ..\backend\db_config_production.ini
echo pool_name = debug_marathon_pool >> ..\backend\db_config_production.ini

REM Import database
echo [INFO] Waiting for database to be available...
aws rds wait db-instance-available --db-instance-identifier debug-marathon-db --region %REGION%

if exist "database_backup.sql" goto :import_db
echo [WARNING] Database backup not found. Please import manually later.
goto :import_done

:import_db
echo [INFO] Importing database to AWS RDS...
mysql -h %DB_ENDPOINT% -u admin -p%DB_PASSWORD% debug_marathon_v3 < database_backup.sql
if %errorlevel% equ 0 goto :import_success
echo [ERROR] Database import failed. You may need to import manually.
goto :import_done

:import_success
echo [INFO] Database imported successfully!

:import_done

REM Display final instructions
echo.
echo ==================================================
echo          MIGRATION SUMMARY
echo ==================================================
echo Application URL: %LOAD_BALANCER_URL%
echo Database Endpoint: %DB_ENDPOINT%
echo S3 Bucket: %S3_BUCKET%
echo.
echo Next Steps:
echo 1. Update your application configuration to use the production database
echo 2. Deploy your application code to the EC2 instances
echo 3. Test the application thoroughly
echo 4. Configure domain name and SSL certificate (optional)
echo.
echo Cost Optimization Notes:
echo - Using t3.micro instances (Free Tier eligible)
echo - Auto Scaling configured for 2-6 instances
echo - Database uses minimal configuration
echo - Estimated monthly cost: $20-50 for 350+ users
echo.
echo Monitoring:
echo - CloudWatch logs are enabled
echo - Auto Scaling will handle traffic spikes
echo - Health checks ensure high availability
echo ==================================================
echo.
echo [INFO] Migration completed successfully!
pause