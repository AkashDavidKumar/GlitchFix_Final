@echo off
echo Checking AWS Deployment Prerequisites...
echo.

set ERROR_COUNT=0

REM Check 1: AWS CLI Installation
echo [CHECK 1] AWS CLI Installation
aws --version >nul 2>&1
if %errorlevel% equ 0 goto :aws_cli_found
echo [❌] AWS CLI is not installed
echo [FIX] Run: winget install Amazon.AWSCLI
set /a ERROR_COUNT+=1
goto :aws_cli_done

:aws_cli_found
echo [✅] AWS CLI is installed
aws --version

:aws_cli_done
echo.

REM Check 2: AWS CLI Configuration
echo [CHECK 2] AWS CLI Configuration
aws sts get-caller-identity >nul 2>&1
if %errorlevel% equ 0 goto :aws_config_found
echo [❌] AWS CLI is not configured
echo [FIX] Run: aws configure
set /a ERROR_COUNT+=1
goto :aws_config_done

:aws_config_found
echo [✅] AWS CLI is configured
aws sts get-caller-identity --query "Account" --output text

:aws_config_done
echo.

REM Check 3: Database Backup
echo [CHECK 3] Database Backup
if not exist "database_backup.sql" goto :db_not_found
dir database_backup.sql | find "database_backup.sql"
echo [✅] Database backup exists
goto :db_check_done

:db_not_found
echo [❌] Database backup not found
echo [FIX] Run: export-database.bat
set /a ERROR_COUNT+=1

:db_check_done
echo.

REM Check 4: CloudFormation Template
echo [CHECK 4] CloudFormation Template
if exist "cloudformation-template.yaml" goto :cf_template_found
echo [❌] CloudFormation template not found
set /a ERROR_COUNT+=1
goto :cf_template_done

:cf_template_found
echo [✅] CloudFormation template exists
if "%ERROR_COUNT%"=="0" goto :validate_template
goto :cf_template_done

:validate_template
echo [INFO] Validating template...
aws cloudformation validate-template --template-body file://cloudformation-template.yaml >nul 2>&1
if %errorlevel% equ 0 goto :template_valid
goto :template_invalid

:template_valid
echo [✅] Template validation passed
goto :cf_template_done

:template_invalid
echo [⚠️] Template validation failed - may need AMI updates
echo [FIX] Run: get-latest-amis.bat
set /a ERROR_COUNT+=1

:cf_template_done
echo.

REM Check 5: Required Scripts
echo [CHECK 5] Required Scripts
if exist "migrate.bat" echo [✅] migrate.bat exists
if not exist "migrate.bat" echo [❌] migrate.bat not found & set /a ERROR_COUNT+=1
if exist "get-latest-amis.bat" echo [✅] get-latest-amis.bat exists  
if not exist "get-latest-amis.bat" echo [❌] get-latest-amis.bat not found & set /a ERROR_COUNT+=1
echo.

REM Summary
echo ========================================
if %ERROR_COUNT% equ 0 goto :all_good
echo [⚠️] Found %ERROR_COUNT% issues that need to be fixed
echo [📋] Please fix the issues above before deployment
goto :summary_done

:all_good
echo [🎉] All prerequisites are ready!
echo [✅] You can proceed with deployment
echo [🚀] Run: migrate.bat to start deployment

:summary_done
echo ========================================
echo.
if %ERROR_COUNT% gtr 0 exit /b 1
pause